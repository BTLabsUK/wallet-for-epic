// SPDX-License-Identifier: Apache-2.0
/// The camera library behind QR scanning on the phones. Free code only, in every build: the
/// camera plugin (CameraX on Android, AVFoundation on iOS, Apache-2.0/BSD) for the picture and
/// zxing-cpp (Apache-2.0, through flutter_zxing) for the codes. No Google ML Kit or Play
/// services. The desktops have their own (lib/src/camera/desktop_qr_camera.dart) and share
/// [CameraTurns] with it; the web has no scanner.
library;

import 'dart:async';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_zxing/flutter_zxing.dart' as zxing;

/// Why the camera is not usable.
enum ScannerError {
  /// The user refused the camera permission.
  denied,

  /// The camera could not start for another reason.
  failed,
}

/// What [ScannerController.start] throws. The error is also kept in
/// [ScannerController.error].
class ScannerException implements Exception {
  const ScannerException(this.error);

  final ScannerError error;

  @override
  String toString() => 'ScannerException($error)';
}

/// One who holds the app's camera in turn: told to give it back when a later one takes it.
abstract interface class CameraHolder {
  /// A later holder took the camera: give it back, and do not restart on your own.
  void yieldCamera();
}

/// The one camera of the app, held by one scanner at a time. The camera plugins keep one
/// camera for the whole app (on Android one preview and one frame reader): a scanner opened
/// while the one before it still had the camera lost its picture and its frames when that one
/// closed, and its own close then failed. A scan screen closes only after its exit transition,
/// so the next one (Scan again, or the QR Payment reader after Home's scan) always came too
/// early. So each start [take]s the camera from the holder before it, and waits for [free]:
/// every camera given back is released by then.
abstract final class CameraTurns {
  static CameraHolder? _holder;
  static Future<void> _free = Future.value();

  /// [holder] takes the camera; the holder before it yields.
  static void take(CameraHolder holder) {
    final previous = _holder;
    _holder = holder;
    if (previous != null && !identical(previous, holder)) previous.yieldCamera();
  }

  /// Whether [holder] still has the camera: a later start or a close takes it.
  static bool holds(CameraHolder holder) => identical(_holder, holder);

  /// Done when every camera given back so far is released.
  static Future<void> get free => _free;

  /// [holder] gives the camera back. [release], if any, runs after every release before it; a
  /// release that fails counts as done.
  static Future<void> giveBack(CameraHolder holder, [Future<void> Function()? release]) {
    if (identical(_holder, holder)) _holder = null;
    if (release == null) return Future.value();
    return CameraTurns.release(release);
  }

  /// Runs [release] after every release before it, holder or not: a camera that opened after
  /// its holder gave it back. One that fails counts as done.
  static Future<void> release(Future<void> Function() release) => _free = _free.then((_) => release()).catchError((Object _) {});

  /// No holder and nothing to release. For tests in fake time: a future made outside a test's
  /// zone never completes inside it.
  @visibleForTesting
  static void reset() {
    _holder = null;
    _free = Future.value();
  }
}

/// The camera of one scan screen, reading QR codes only. Started by hand, so the permission
/// prompt can run under the auto-lock hold.
class ScannerController extends ChangeNotifier implements CameraHolder {
  /// With [everyFrame], [codes] hands out the code of every frame, repeats included (an
  /// animated code changes six times a second); without, repeats of one code are dropped.
  ScannerController({this.everyFrame = false});

  final bool everyFrame;

  /// Starts and stops zxing's worker, which is shared and counts its users.
  @visibleForTesting
  static Future<void> Function() startReading = zxing.zx.startCameraProcessing;
  @visibleForTesting
  static void Function() stopReading = zxing.zx.stopCameraProcessing;

  final StreamController<String> _codes = StreamController<String>.broadcast();
  CameraController? _camera;
  ScannerError? _error;
  bool _torchAvailable = false;
  bool _torchOn = false;
  bool _decoding = false;
  bool _closed = false;
  bool _starting = false;

  /// This controller started zxing's worker and has not stopped it.
  bool _reading = false;
  String? _last;
  /// The app left the front while a start was under way: the permission prompt, which on
  /// Android makes the app inactive and then resumed.
  bool _leftWhileStarting = false;
  late final _lifecycle = ScannerLifecycle(onPause: _pause, onResume: _resume);

  ScannerError? get error => _error;

  bool get torchAvailable => _torchAvailable;

  bool get torchOn => _torchOn;

  /// The trimmed text of each code read, empty ones left out.
  Stream<String> get codes => _codes.stream;

  void _changed() {
    if (!_closed) notifyListeners();
  }

  /// Whether a later start or a close took the camera from this start.
  bool get _cancelled => _closed || !CameraTurns.holds(this);

  Future<void> start() async {
    if (_closed || _starting || (_camera?.value.isStreamingImages ?? false)) {
      return;
    }
    CameraTurns.take(this);
    _lifecycle.watch();
    _starting = true;
    _error = null;
    _changed();
    try {
      // The camera and zxing's worker given back by any scanner are released first.
      await CameraTurns.free;
      if (_cancelled) return;
      var camera = _camera;
      if (camera == null) {
        final cameras = await availableCameras();
        if (_cancelled) return;
        if (cameras.isEmpty) {
          throw CameraException('NoCamera', 'No camera on this device');
        }
        final back = cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => cameras.first,
        );
        // 720p: dense codes stay sharp, and zxing-cpp reads a frame in a few ms.
        camera = CameraController(
          back,
          ResolutionPreset.high,
          enableAudio: false,
          imageFormatGroup: ImageFormatGroup.yuv420,
        );
        _camera = camera;
      }
      if (!camera.value.isInitialized) await camera.initialize();
      if (_cancelled) return;
      // The camera API does not say whether there is a flash: offered on a back camera, and
      // taken away when switching it on fails.
      _torchAvailable =
          camera.description.lensDirection == CameraLensDirection.back;
      if (!_reading) {
        _reading = true;
        try {
          await startReading();
        } catch (error) {
          // zxing took its count back.
          _reading = false;
          throw CameraException('ReaderFailed', '$error');
        }
      }
      if (_cancelled) return;
      await camera.startImageStream(_onFrame);
      _changed();
    } on CameraException catch (error) {
      // Given up for a later scanner or a close: not this screen's error.
      if (_cancelled) return;
      // CameraAccessDenied, CameraAccessDeniedWithoutPrompt, CameraAccessRestricted.
      _error = error.code.startsWith('CameraAccess')
          ? ScannerError.denied
          : ScannerError.failed;
      unawaited(_release());
      _changed();
      throw ScannerException(_error!);
    } finally {
      _starting = false;
    }
  }

  /// Gives the camera back while the app is in the background: the system takes it, and the
  /// old controller shows black from then on. [ScannerLifecycle] starts it again on return.
  /// Not while a start is under way: the permission prompt itself makes the app inactive.
  Future<void> _pause() {
    if (!_starting) return _release();
    _leftWhileStarting = true;
    return Future.value();
  }

  /// Starts the camera again on return, unless the trip away was the permission prompt: that
  /// start has its answer, and a refusal shown as [error] would otherwise ask again at once,
  /// over and over (Android removes an app that opens the prompt that fast).
  Future<void> _resume() {
    if (_leftWhileStarting) {
      _leftWhileStarting = false;
      return Future.value();
    }
    return start();
  }

  /// A later scanner takes the camera: this one gives it back and no longer restarts on
  /// its own. Its screen is closing; Try again or a new start takes the camera back.
  @override
  void yieldCamera() {
    _lifecycle.stop();
    unawaited(_release());
  }

  /// Gives back the camera and zxing's worker, after every release before it. A camera the
  /// plugin let go of already fails to close: it is released all the same.
  Future<void> _release() {
    final camera = _camera;
    final reading = _reading;
    _camera = null;
    _reading = false;
    _torchOn = false;
    if (camera == null && !reading) return CameraTurns.giveBack(this);
    _changed();
    return CameraTurns.giveBack(this, () async {
      if (camera != null) {
        try {
          if (camera.value.isStreamingImages) await camera.stopImageStream();
        } catch (_) {
          // Released anyway.
        }
        try {
          await camera.dispose();
        } catch (_) {
          // Released anyway.
        }
      }
      if (reading) stopReading();
    });
  }

  /// Reads the frames one at a time: those that come while one is read are dropped.
  Future<void> _onFrame(CameraImage image) async {
    if (_decoding || _closed) return;
    _decoding = true;
    try {
      final text = await readFrame(image);
      if (_closed || text == null) return;
      if (!everyFrame && text == _last) return;
      _last = text;
      _codes.add(text);
    } catch (_) {
      // A frame that fails to read is like one without a code.
    } finally {
      _decoding = false;
    }
  }

  Future<void> toggleTorch() async {
    final camera = _camera;
    if (camera == null || !camera.value.isInitialized || !_torchAvailable) {
      return;
    }
    try {
      await camera.setFlashMode(_torchOn ? FlashMode.off : FlashMode.torch);
      _torchOn = !_torchOn;
    } on CameraException {
      _torchAvailable = false;
      _torchOn = false;
    }
    _changed();
  }

  /// 2× when [twice], else 1×.
  Future<void> setZoom({required bool twice}) async {
    final camera = _camera;
    if (camera == null || !camera.value.isInitialized) return;
    try {
      final min = await camera.getMinZoomLevel();
      final max = await camera.getMaxZoomLevel();
      await camera.setZoomLevel((twice ? 2.0 : 1.0).clamp(min, max));
    } on CameraException {
      // Zoom is a help, not a must.
    }
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _lifecycle.stop();
    await _release();
    await _codes.close();
    dispose();
  }
}

/// Calls [onPause] when the app leaves the foreground and [onResume] when it is back, once
/// each, from [watch] until [stop]. [onResume] comes only after an [onPause], so a screen
/// that came back from the system settings tries the camera again. Without
/// [pauseWhenInactive] (the desktops) only a hidden or minimised window pauses: a window that
/// lost the focus keeps scanning.
class ScannerLifecycle with WidgetsBindingObserver {
  ScannerLifecycle({required this.onPause, required this.onResume, this.pauseWhenInactive = true});

  final Future<void> Function() onPause;
  final Future<void> Function() onResume;
  final bool pauseWhenInactive;
  bool _watching = false;
  bool _paused = false;

  void watch() {
    if (_watching) return;
    _watching = true;
    WidgetsBinding.instance.addObserver(this);
  }

  void stop() {
    if (!_watching) return;
    _watching = false;
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive when !pauseWhenInactive:
        break;
      case AppLifecycleState.inactive ||
          AppLifecycleState.hidden ||
          AppLifecycleState.paused:
        if (_paused) return;
        _paused = true;
        unawaited(onPause());
      case AppLifecycleState.resumed:
        if (!_paused) return;
        _paused = false;
        unawaited(
          onResume().catchError((Object _) {
            // A failed restart is kept in the controller's error, which the screen shows.
          }),
        );
      case AppLifecycleState.detached:
        break;
    }
  }
}

/// How the scanners read a picture of [width] by [height] pixels in [imageFormat]: QR codes
/// only, dark on light as usual and light on dark (another wallet's dark theme may draw its
/// code that way), with the harder search and downscaled passes that catch dense, small, tilted
/// or logo codes (test/scan/qr_style_matrix_test.dart).
zxing.DecodeParams qrDecodeParams(int imageFormat, int width, int height) => zxing.DecodeParams(
  imageFormat: imageFormat,
  format: zxing.Format.qrCode,
  width: width,
  height: height,
  tryInverted: true,
  tryHarder: true,
  tryDownscale: true,
);

/// The trimmed text of the QR code in one camera frame, or null. Decodes on zxing's worker
/// isolate, which [ScannerController.start] starts.
Future<String?> readFrame(CameraImage image) async {
  final format = zxing.cameraImageFormat(image);
  if (format == zxing.ImageFormat.none) return null;
  final code = await zxing.zx.processCameraImage(
    image,
    qrDecodeParams(format, image.width, image.height),
  );
  final text = code.isValid ? code.text?.trim() : null;
  return text == null || text.isEmpty ? null : text;
}

/// The camera picture of [controller], filling its parent; [errorBuilder] draws what shows
/// instead while the camera is not usable (nothing by default).
class ScannerPreview extends StatelessWidget {
  const ScannerPreview({
    super.key,
    required this.controller,
    this.errorBuilder,
  });

  final ScannerController controller;
  final Widget Function(BuildContext context, ScannerError error)? errorBuilder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      if (controller.error case final error?) {
        return errorBuilder?.call(context, error) ?? const SizedBox.shrink();
      }
      final camera = controller._camera;
      final size = camera?.value.previewSize;
      if (camera == null || !camera.value.isInitialized || size == null) {
        return const ColoredBox(color: Colors.black);
      }
      // CameraPreview sizes itself by the orientation the camera reports: landscape on a
      // tablet held sideways (whose portrait lock Android ignores on large screens), else
      // upright. Give it a box of the same shape, then cover the frame.
      return ValueListenableBuilder<CameraValue>(
        valueListenable: camera,
        builder: (context, value, _) {
          final box = previewBox(size, previewOrientation(value));
          return ColoredBox(
            color: Colors.black,
            child: ClipRect(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(width: box.width, height: box.height, child: CameraPreview(camera)),
              ),
            ),
          );
        },
      );
    },
  );
}

/// The orientation CameraPreview lays itself out by (camera 0.12): the recording, paused or
/// locked one first, else the device's.
DeviceOrientation previewOrientation(CameraValue v) => v.isRecordingVideo
    ? v.recordingOrientation ?? v.deviceOrientation
    : v.previewPauseOrientation ?? v.lockedCaptureOrientation ?? v.deviceOrientation;

/// The box CameraPreview fills without stretching for a camera [previewSize] (as the camera
/// reports it) in [orientation]: the preview's own shape when landscape, turned upright
/// otherwise. CameraPreview's AspectRatio follows the same rule; a box of another shape
/// squeezes the picture.
Size previewBox(Size previewSize, DeviceOrientation orientation) {
  final landscape = orientation == DeviceOrientation.landscapeLeft || orientation == DeviceOrientation.landscapeRight;
  return landscape ? previewSize : previewSize.flipped;
}
