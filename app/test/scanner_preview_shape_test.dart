// SPDX-License-Identifier: Apache-2.0
// Report 2026-11-30 (26.11.8, Android tablet in landscape as the merchant): the rear camera's
// picture was stretched tall and thin, so the payer's answer code could not be read. Android
// ignores the scanner's portrait lock on large screens; the scanner then gave CameraPreview a
// portrait box while CameraPreview sized its picture for landscape. The box now follows the
// orientation CameraPreview uses.
import 'dart:async';

import 'package:camera/camera.dart' show CameraPreview;
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:epic_wallet/src/ui/scanner_backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// A back camera with a 1280x720 picture whose device orientation the test sets.
class TurningCamera extends CameraPlatform {
  TurningCamera(this.orientation);

  final DeviceOrientation orientation;

  @override
  Future<List<CameraDescription>> availableCameras() async => const [
    CameraDescription(name: '0', lensDirection: CameraLensDirection.back, sensorOrientation: 90),
  ];

  @override
  Future<int> createCameraWithSettings(CameraDescription description, MediaSettings? settings) async => 1;

  @override
  Future<void> initializeCamera(int cameraId, {ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown}) async {}

  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int cameraId) =>
      Stream.value(CameraInitializedEvent(cameraId, 1280, 720, ExposureMode.auto, true, FocusMode.auto, true));

  @override
  Stream<CameraErrorEvent> onCameraError(int cameraId) => StreamController<CameraErrorEvent>().stream;

  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() =>
      Stream.value(DeviceOrientationChangedEvent(orientation));

  @override
  bool supportsImageStreaming() => true;

  @override
  Stream<CameraImageData> onStreamedFrameAvailable(int cameraId, {CameraImageStreamOptions? options}) =>
      StreamController<CameraImageData>().stream;

  @override
  Widget buildPreview(int cameraId) => const ColoredBox(color: Colors.green);

  @override
  Future<void> dispose(int cameraId) async {}
}

void main() {
  test('the box takes the shape CameraPreview draws in each orientation', () {
    const camera = Size(1280, 720);
    expect(previewBox(camera, DeviceOrientation.landscapeLeft), camera);
    expect(previewBox(camera, DeviceOrientation.landscapeRight), camera);
    expect(previewBox(camera, DeviceOrientation.portraitUp), const Size(720, 1280));
    expect(previewBox(camera, DeviceOrientation.portraitDown), const Size(720, 1280));
  });

  for (final o in [DeviceOrientation.landscapeLeft, DeviceOrientation.portraitUp]) {
    testWidgets('the camera picture keeps its shape: $o', (tester) async {
      CameraPlatform.instance = TurningCamera(o);
      ScannerController.startReading = () async {};
      ScannerController.stopReading = () {};
      final scanner = ScannerController();
      await tester.runAsync(scanner.start);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: SizedBox.square(dimension: 400, child: ScannerPreview(controller: scanner))),
        ),
      );
      await tester.pump();

      final landscape = o == DeviceOrientation.landscapeLeft;
      final drawn = tester.getSize(find.byType(CameraPreview));
      // CameraPreview's AspectRatio asks for 16:9 in landscape, 9:16 upright; a box of the
      // other shape forces it and stretches the picture.
      expect(drawn.width / drawn.height, closeTo(landscape ? 1280 / 720 : 720 / 1280, 0.001));
      // Cover: the square target is filled, nothing left black.
      final shown = tester.getSize(find.byType(ScannerPreview));
      expect(shown, const Size(400, 400));

      await tester.runAsync(scanner.close);
    });
  }
}
