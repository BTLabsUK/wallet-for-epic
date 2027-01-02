#ifndef RUNNER_HELLO_H_
#define RUNNER_HELLO_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <windows.h>

#include <cstdint>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <vector>

// epic_wallet/hello: Windows Hello keys for lib/src/desktop/data/hello_seal.dart. A key lives in
// Windows (in the TPM where there is one) and signs only after the user confirmed with Windows
// Hello. Calls run on a thread of their own; answers come back on the window's thread.
class Hello {
 public:
  void Init(HWND window, flutter::BinaryMessenger* messenger);
  void Shutdown();
  std::optional<LRESULT> HandleMessage(UINT message);

 private:
  static constexpr UINT kAnswerMessage = WM_APP + 0x48;

  // The answer to one call: a value, or KeyCredentialStatus (or an HRESULT) as the error's code.
  struct Answer {
    uint64_t id = 0;
    flutter::EncodableValue value;
    int status = 0;
  };

  // Shared with the threads; outlives the window while a system dialog is open.
  struct Answers {
    std::mutex mutex;
    HWND window = nullptr;
    std::vector<Answer> ready;
  };

  static Answer Run(const std::string& method, const std::wstring& name, const std::vector<uint8_t>& challenge);

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  // Only ever touched on the window's thread: a result must not outlive the engine.
  std::map<uint64_t, std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>> waiting_;
  uint64_t last_id_ = 0;
  std::shared_ptr<Answers> answers_ = std::make_shared<Answers>();
};

#endif  // RUNNER_HELLO_H_
