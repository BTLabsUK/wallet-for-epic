// SPDX-License-Identifier: Apache-2.0
/// Transaction files, the way epic-wallet's CLI exchanges them: the sender writes a slate file
/// (`send -m file`), the recipient answers with `<same name>.response` (`receive -i`), and the
/// sender finalizes that (`finalize -i`). The contents are slate JSON.
///
/// Files go out through the system save dialog, or on phones through the share sheet. In the
/// browser a save is a download (`slate_files_web.dart`).
library;

import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'app_log.dart';
import 'l10n.dart' show LocalizedFormatException;
import 'sealed_text.dart';
import 'slate_files_io.dart'
    if (dart.library.js_interop) 'slate_files_web.dart';

export 'sealed_text.dart';
export 'slate_files_io.dart'
    if (dart.library.js_interop) 'slate_files_web.dart'
    show saveBytesToDevice, shareBytes, clearSharedFiles;

/// Slate files are a few kilobytes; anything far larger is not one.
const int maxSlateFileBytes = 1 << 20;

/// A transaction file read from disk.
class SlateFile {
  const SlateFile({required this.name, required this.json});

  final String name;
  final String json;
}

/// The first 8 characters of a slate id: short enough that a phone shows a file's whole name,
/// ending included.
String shortSlateId(String slateId) =>
    slateId.length <= 8 ? slateId : slateId.substring(0, 8);

/// The date a file of ours carries, `yy-mm-dd` of [at] (now, local time, when null), so files
/// sort by day in a folder.
String fileDatePrefix([DateTime? at]) {
  final d = at ?? DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.year % 100)}-${two(d.month)}-${two(d.day)}';
}

/// What a file of ours holds, the word after the id in its name.
enum FileWhat { payment, invoice, finished }

/// `<yy-mm-dd>-<first 8 of the slate id>-<what>.<format>`: the name of every file this app makes,
/// dated [at] (now when null). [format] is `tx` (classic slate JSON), `epictx` (epic1) or
/// `epicsealed` (sealed for a paired contact).
String ownFileName(String slateId, {FileWhat what = FileWhat.payment, String format = 'tx', DateTime? at}) =>
    '${fileDatePrefix(at)}-${shortSlateId(slateId)}-${what.name}.$format';

/// A new payment file, `26-12-01-ab12cd34-payment.tx`.
String sendFileName(String slateId, {DateTime? at}) => ownFileName(slateId, at: at);

/// A new invoice (payment request) file, `26-12-01-ab12cd34-invoice.tx`.
String invoiceFileName(String slateId, {DateTime? at}) => ownFileName(slateId, what: FileWhat.invoice, at: at);

/// A payment file sealed for a paired contact (RFC 3.5), `26-12-01-ab12cd34-payment.epicsealed`,
/// or `.epictx` for the native text of [text] (the sealed text to save under the name).
// Still `.epicsealed`: the switch to `.epictx` follows once 26.11.9+ (reads by content) is widely installed.
String sealedFileName(String slateId, {String? text, DateTime? at}) => ownFileName(slateId, format: sealedExtensionOf(text), at: at);

/// A payment finished but not posted (LEPIC's final slate), `26-12-01-ab12cd34-finished.tx`,
/// dated [at], the day the payment was made.
String finishedFileName(String slateId, {DateTime? at}) => ownFileName(slateId, what: FileWhat.finished, at: at);

/// The answer to a file: the answered file's name plus `.response`, the rule stock epic-wallet's
/// `receive -i` follows, so the answer sorts right after its file. [loaded] is the file read
/// (its name; folders are dropped): any app's name is kept (`Pool-4471.tx.response`,
/// `ab12cd34.tx.response`). Pasted text and a scan have no file: the answer takes the name
/// this app would give the answered file, dated [at] (today), what it is [what] and its
/// [format], `26-12-01-ab12cd34-payment.tx.response`.
String replyFileName(String slateId, {String? loaded, FileWhat what = FileWhat.payment, String format = 'tx', DateTime? at}) {
  final name = loaded == null ? null : plainFileName(loaded);
  return '${name ?? ownFileName(slateId, what: what, format: format, at: at)}.response';
}

/// [name] as one file name in a folder, or null when nothing is left: the part after the last
/// `/` or `\`, without controls and `:` (a drive or a Windows stream), never `.` or `..`. A
/// name another app gives a file never writes outside the folder it is saved in.
String? plainFileName(String name) {
  final last = name.split(RegExp(r'[\\/]')).last.replaceAll(RegExp(r'[\u0000-\u001f\u007f:]'), '').trim();
  return last.isEmpty || last == '.' || last == '..' ? null : last;
}

/// [name] if [taken] says it is free, else `-2`, `-3`, ... before the first dot, which in this
/// app's names is right after the what word (`26-12-01-ab12cd34-payment-2.tx`,
/// `26-12-01-ab12cd34-payment-2.tx.response`). Reading never depends on names; this only keeps
/// a save from overwriting another file.
String uniqueFileName(String name, bool Function(String candidate) taken) {
  if (!taken(name)) return name;
  final dot = name.indexOf('.');
  final stem = dot <= 0 ? name : name.substring(0, dot);
  final suffix = dot <= 0 ? '' : name.substring(dot);
  for (var n = 2;; n++) {
    final candidate = '$stem-$n$suffix';
    if (!taken(candidate)) return candidate;
  }
}

/// Reads a picked file's bytes as slate JSON, refusing files that cannot be one.
String decodeSlateFile(List<int> bytes) {
  if (bytes.length > maxSlateFileBytes) {
    throw LocalizedFormatException((l) => l.slateFileTooLarge);
  }
  final String text;
  try {
    text = utf8.decode(bytes).trim();
  } on FormatException {
    throw LocalizedFormatException((l) => l.slateNotTransactionFile);
  }
  // A sealed file holds armored text, opened by the pairing engine (RFC 3.5).
  if (!text.startsWith('{') && !isSealedText(text)) {
    throw LocalizedFormatException((l) => l.slateNotTransactionFile);
  }
  return text;
}

/// Whether this platform has a share sheet that takes files.
bool get canShareFiles =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

abstract interface class SlateFiles {
  /// Saves [json] as a file called [name] where the user chooses, in a system dialog titled
  /// [dialogTitle]. Returns false if they cancelled.
  Future<bool> save({
    required String name,
    required String json,
    required String dialogTitle,
  });

  /// Whether [share] works here. Many phones' share sheets have no "save to files" target, so
  /// [save] comes first and sharing is the second option.
  bool get canShare;

  /// Hands [json] over as a file called [name] through the share sheet. Returns false if the
  /// user dismissed it.
  Future<bool> share({required String name, required String json});

  /// Lets the user pick a transaction file in a system dialog titled [dialogTitle], or returns
  /// null if they cancelled.
  Future<SlateFile?> pick({required String dialogTitle});

  /// Whether [shareText] opens a share sheet on this platform.
  bool get canShareText;

  /// Shares plain [text], such as the wallet's address, through the share sheet.
  Future<void> shareText(String text);

  /// Shares a PNG [png] called [name] with [text] as its message, through the share sheet, so
  /// a chat shows the picture and the text stays copyable. Only where [canShare].
  Future<void> shareImage({
    required String name,
    required Uint8List png,
    required String text,
  });
}

class PlatformSlateFiles implements SlateFiles {
  const PlatformSlateFiles();

  @override
  Future<bool> save({
    required String name,
    required String json,
    required String dialogTitle,
  }) => saveBytesToDevice(
    name: name,
    bytes: Uint8List.fromList(utf8.encode(json)),
    dialogTitle: dialogTitle,
  );

  @override
  bool get canShare => canShareFiles;

  @override
  Future<bool> share({required String name, required String json}) =>
      shareBytes(name: name, bytes: Uint8List.fromList(utf8.encode(json)));

  @override
  Future<SlateFile?> pick({required String dialogTitle}) async {
    final file = await FilePicker.pickFile(dialogTitle: dialogTitle);
    if (file == null) return null;
    final length = await file.length();
    if (length != null && length > maxSlateFileBytes) {
      throw LocalizedFormatException((l) => l.slateFileTooLarge);
    }
    return SlateFile(
      name: file.name,
      json: decodeSlateFile(await file.readAsBytes()),
    );
  }

  @override
  bool get canShareText =>
      canShareFiles ||
      (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS);

  @override
  Future<void> shareText(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Future<void> shareImage({
    required String name,
    required Uint8List png,
    required String text,
  }) => shareBytes(name: name, bytes: png, mimeType: 'image/png', text: text);
}

/// An image handed to [SlateFiles.shareImage], as [FakeSlateFiles] records it.
typedef SharedImage = ({String name, Uint8List png, String text});

/// Records saves and shares and hands out queued picks, for widget tests.
class FakeSlateFiles implements SlateFiles {
  final List<SlateFile> saved = [];
  final List<SlateFile> shared = [];
  final List<SlateFile?> picks = [];
  final List<String> sharedTexts = [];
  final List<SharedImage> sharedImages = [];

  @override
  bool canShare = true;

  @override
  bool get canShareText => true;

  @override
  Future<void> shareText(String text) async => sharedTexts.add(text);

  @override
  Future<void> shareImage({
    required String name,
    required Uint8List png,
    required String text,
  }) async => sharedImages.add((name: name, png: png, text: text));

  @override
  Future<bool> save({
    required String name,
    required String json,
    required String dialogTitle,
  }) async {
    saved.add(SlateFile(name: name, json: json));
    return true;
  }

  @override
  Future<bool> share({required String name, required String json}) async {
    shared.add(SlateFile(name: name, json: json));
    return true;
  }

  @override
  Future<SlateFile?> pick({required String dialogTitle}) async =>
      picks.isEmpty ? null : picks.removeAt(0);
}

final slateFilesProvider = Provider<SlateFiles>(
  (ref) => const PlatformSlateFiles(),
);

/// Transaction files other apps hand to the wallet (Android VIEW and SEND intents), waiting
/// until a wallet is open to handle them.
final incomingSlateProvider =
    NotifierProvider<IncomingSlateNotifier, SlateFile?>(
      IncomingSlateNotifier.new,
    );

/// Why a file another app handed over cannot be opened, waiting like [incomingSlateProvider]
/// until a wallet is open to say it.
enum IncomingFileError { tooLarge, unreadable }

final incomingFileErrorProvider = NotifierProvider<IncomingFileErrorNotifier, IncomingFileError?>(IncomingFileErrorNotifier.new);

class IncomingFileErrorNotifier extends Notifier<IncomingFileError?> {
  @override
  IncomingFileError? build() => null;

  void put(IncomingFileError error) => state = error;

  /// Hands the waiting error over and forgets it.
  IncomingFileError? take() {
    final error = state;
    state = null;
    return error;
  }
}

class IncomingSlateNotifier extends Notifier<SlateFile?> {
  static const MethodChannel _channel = MethodChannel(
    'epic_wallet/incoming_slate',
  );

  @override
  SlateFile? build() {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'incoming') throw MissingPluginException();
      _accept(call.arguments);
    });
    ref.onDispose(() => _channel.setMethodCallHandler(null));
    _channel.invokeMethod<Object?>('takePending').then(_accept).catchError((
      Object error,
    ) {
      // No native side (desktop, tests): nothing can have been shared in.
      if (error is! MissingPluginException) {
        logWarn('files', 'no pending shared file: $error');
      }
    });
    return null;
  }

  void _accept(Object? arguments) {
    if (arguments is! Map) return;
    if (IncomingFileError.values.asNameMap()[arguments['error']] case final error?) {
      ref.read(incomingFileErrorProvider.notifier).put(error);
      return;
    }
    final name = arguments['name'];
    final text = arguments['text'];
    if (name is! String || text is! String) return;
    state = SlateFile(name: name, json: text.trim());
  }

  /// Hands the waiting file over and forgets it.
  SlateFile? take() {
    final file = state;
    state = null;
    return file;
  }

  /// For tests.
  void deliver(SlateFile file) => state = file;
}
