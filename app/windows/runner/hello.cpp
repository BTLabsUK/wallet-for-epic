#include "hello.h"

#include <flutter/standard_method_codec.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Security.Credentials.h>
#include <winrt/Windows.Storage.Streams.h>

#include <atomic>
#include <cstdint>
#include <string>
#include <thread>
#include <utility>

namespace {

namespace cred = winrt::Windows::Security::Credentials;
namespace streams = winrt::Windows::Storage::Streams;
using flutter::EncodableMap;
using flutter::EncodableValue;

// The Hello dialog belongs to another process and opens behind the window of a desktop app:
// bring it to the front as soon as it is there.
class DialogRaiser {
 public:
  DialogRaiser() : thread_([this] {
    for (int i = 0; i < 100 && !done_; ++i) {
      if (HWND dialog = ::FindWindowW(L"Credential Dialog Xaml Host", nullptr)) {
        ::SetForegroundWindow(dialog);
        return;
      }
      ::Sleep(50);
    }
  }) {}
  ~DialogRaiser() {
    done_ = true;
    thread_.join();
  }

 private:
  std::atomic<bool> done_{false};
  std::thread thread_;
};

}  // namespace

Hello::Answer Hello::Run(const std::string& method, const std::wstring& name, const std::vector<uint8_t>& challenge) {
  if (method == "available") {
    return {0, EncodableValue(cred::KeyCredentialManager::IsSupportedAsync().get())};
  }
  if (method == "delete") {
    cred::KeyCredentialManager::DeleteAsync(name).get();
    return Answer();
  }
  DialogRaiser raise;
  if (method == "create") {
    auto made = cred::KeyCredentialManager::RequestCreateAsync(
                    name, cred::KeyCredentialCreationOption::ReplaceExisting).get();
    return {0, EncodableValue(), static_cast<int>(made.Status())};
  }
  auto opened = cred::KeyCredentialManager::OpenAsync(name).get();
  if (opened.Status() != cred::KeyCredentialStatus::Success) {
    return {0, EncodableValue(), static_cast<int>(opened.Status())};
  }
  streams::DataWriter writer;
  writer.WriteBytes(challenge);
  auto result = opened.Credential().RequestSignAsync(writer.DetachBuffer()).get();
  if (result.Status() != cred::KeyCredentialStatus::Success) {
    return {0, EncodableValue(), static_cast<int>(result.Status())};
  }
  auto buffer = result.Result();
  std::vector<uint8_t> signature(buffer.Length());
  streams::DataReader::FromBuffer(buffer).ReadBytes(signature);
  return {0, EncodableValue(std::move(signature))};
}

void Hello::Init(HWND window, flutter::BinaryMessenger* messenger) {
  answers_->window = window;
  channel_ = std::make_unique<flutter::MethodChannel<EncodableValue>>(
      messenger, "epic_wallet/hello", &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler([this](const flutter::MethodCall<EncodableValue>& call,
                                                      std::unique_ptr<flutter::MethodResult<EncodableValue>> result) {
    const std::string method = call.method_name();
    if (method != "available" && method != "create" && method != "sign" && method != "delete") {
      result->NotImplemented();
      return;
    }
    std::wstring name;
    std::vector<uint8_t> challenge;
    if (const auto* args = std::get_if<EncodableMap>(call.arguments())) {
      if (auto it = args->find(EncodableValue("name")); it != args->end()) {
        if (const auto* text = std::get_if<std::string>(&it->second)) name = winrt::to_hstring(*text);
      }
      if (auto it = args->find(EncodableValue("challenge")); it != args->end()) {
        if (const auto* bytes = std::get_if<std::vector<uint8_t>>(&it->second)) challenge = *bytes;
      }
    }
    const uint64_t id = ++last_id_;
    waiting_[id] = std::move(result);
    auto work = [answers = answers_, id, method, name, challenge] {
      Answer answer;
      try {
        // Multithreaded: waiting for an async call is allowed here.
        winrt::init_apartment();
        try {
          answer = Run(method, name, challenge);
        } catch (const winrt::hresult_error& e) {
          answer.status = e.code();
        }
        winrt::uninit_apartment();
      } catch (...) {
        answer.status = E_FAIL;
      }
      answer.id = id;
      std::lock_guard<std::mutex> lock(answers->mutex);
      if (answers->window == nullptr) return;
      answers->ready.push_back(std::move(answer));
      ::PostMessage(answers->window, kAnswerMessage, 0, 0);
    };
    try {
      std::thread(work).detach();
    } catch (...) {
      auto reply = std::move(waiting_[id]);
      waiting_.erase(id);
      reply->Error(std::to_string(E_FAIL));
    }
  });
}

void Hello::Shutdown() {
  {
    std::lock_guard<std::mutex> lock(answers_->mutex);
    answers_->window = nullptr;
    answers_->ready.clear();
  }
  waiting_.clear();
  channel_ = nullptr;
}

std::optional<LRESULT> Hello::HandleMessage(UINT message) {
  if (message != kAnswerMessage) return std::nullopt;
  std::vector<Answer> ready;
  {
    std::lock_guard<std::mutex> lock(answers_->mutex);
    ready.swap(answers_->ready);
  }
  for (const auto& answer : ready) {
    auto found = waiting_.find(answer.id);
    if (found == waiting_.end()) continue;
    auto reply = std::move(found->second);
    waiting_.erase(found);
    if (answer.status == 0) {
      reply->Success(answer.value);
    } else {
      reply->Error(std::to_string(answer.status));
    }
  }
  return 0;
}
