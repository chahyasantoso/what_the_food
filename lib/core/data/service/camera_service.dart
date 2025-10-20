import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraService {
  CameraController? _controller;

  bool get isReady => _controller?.value.isInitialized == true;
  bool get isStreaming => _controller?.value.isStreamingImages == true;

  Future<bool> ensurePermission() async {
    final r = await Permission.camera.request();
    return r.isGranted;
  }

  Future<List<CameraDescription>> listCameras() => availableCameras();

  Future<CameraController> start(CameraDescription description) async {
    await stop();
    final ctrl = CameraController(
      description,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.yuv420
          : ImageFormatGroup.bgra8888,
    );

    try {
      await ctrl.initialize();
      _controller = ctrl;
      return ctrl;
    } catch (e) {
      await ctrl.dispose();
      throw StateError('Camera init failed: $e');
    }
  }

  Future<void> stop() async {
    await stopStream();

    final oldController = _controller;
    _controller = null;
    await oldController?.dispose();
  }

  Future<XFile> capture() async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) {
      throw StateError('Camera not ready');
    }
    if (ctrl.value.isStreamingImages) {
      throw StateError('Stop image stream before capture');
    }
    return ctrl.takePicture();
  }

  Future<void> startStream(void Function(CameraImage) onAvailable) async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) {
      throw StateError('Camera not ready to stream');
    }
    if (ctrl.value.isStreamingImages) return;

    await ctrl.startImageStream(onAvailable);
  }

  Future<void> stopStream() async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isStreamingImages) return;
    await ctrl.stopImageStream();
  }

  Future<void> pausePreview() async {
    final ctrl = _controller;
    if (ctrl == null) return;
    await ctrl.pausePreview();
  }

  Future<void> resumePreview() async {
    final ctrl = _controller;
    if (ctrl == null) return;
    await ctrl.resumePreview();
  }
}
