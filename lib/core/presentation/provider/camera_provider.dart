import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:what_the_food/core/data/service/camera_service.dart';

import '../state/camera_state.dart';
import '../state/capture_state.dart';
import '../state/stream_state.dart';

class CameraProvider extends ChangeNotifier {
  final CameraService _cameraService;
  CameraProvider(this._cameraService);

  CameraState _state = const CameraInitial();
  CameraState get state => _state;

  CaptureState _captureState = const CaptureIdle();
  CaptureState get captureState => _captureState;

  StreamState _streamState = const StreamIdle();
  StreamState get streamState => _streamState;

  List<CameraDescription> _cameras = [];
  int _selected = 1;

  Future<void> init() async {
    _state = const CameraLoading();
    notifyListeners();

    final isPermissionGranted = await _cameraService.ensurePermission();
    if (!isPermissionGranted) {
      _state = const CameraError("Give permission to use camera");
      notifyListeners();
      return;
    }

    _cameras = await _cameraService.listCameras();
  }

  Future<void> startCamera() async {
    if (_cameras.isEmpty) {
      _state = const CameraError('No cameras to start');
      notifyListeners();
      return;
    }

    _state = const CameraLoading();
    notifyListeners();
    try {
      final ctrl = await _cameraService.start(_cameras[_selected]);
      _state = CameraReady(controller: ctrl);
      notifyListeners();
    } catch (e) {
      _state = CameraError('Start failed: $e');
      notifyListeners();
    }
  }

  Future<void> stopCamera() async {
    if (!_cameraService.isReady) return;

    _state = const CameraLoading();
    notifyListeners();
    try {
      await _cameraService.stop();
      _state = const CameraInitial();
      _captureState = const CaptureIdle();
      _streamState = const StreamIdle();
      notifyListeners();
    } catch (e) {
      _state = CameraError('Stop failed: $e');
      notifyListeners();
    }
  }

  Future<void> selectCamera(int index) async {
    if (index < 0 || index >= _cameras.length) return;
    if (_cameraService.isStreaming) await stopStream();

    _selected = index;
    await startCamera();
  }

  Future<void> switchCamera() async {
    if (_cameras.length < 2) return;
    if (_cameraService.isStreaming) await stopStream();

    _selected = (_selected + 1) % _cameras.length;
    await startCamera();
  }

  Future<void> capture() async {
    if (_state is! CameraReady || !_cameraService.isReady) return;
    if (_captureState is CaptureInProgress) return;
    if (_cameraService.isStreaming) await stopStream();

    _captureState = const CaptureInProgress();
    notifyListeners();
    try {
      final captureFile = await _cameraService.capture();
      _captureState = CaptureSuccess(captureFile);
      notifyListeners();
    } catch (e) {
      _captureState = CaptureError('$e');
      notifyListeners();
    }
  }

  void resetCaptureState() {
    _captureState = const CaptureIdle();
    notifyListeners();
  }

  Future<void> startStream(void Function(CameraImage) onAvailable) async {
    if (_state is! CameraReady || !_cameraService.isReady) return;
    if (_streamState is StreamStarting || _cameraService.isStreaming) return;

    _streamState = const StreamStarting();
    notifyListeners();
    try {
      await _cameraService.startStream(onAvailable);
      _streamState = const StreamRunning();
      notifyListeners();
    } catch (e) {
      _streamState = StreamError('$e');
      notifyListeners();
    }
  }

  Future<void> stopStream() async {
    try {
      await _cameraService.stopStream();
      _streamState = const StreamIdle();
      notifyListeners();
    } catch (e) {
      _streamState = StreamError('Failed to stop stream: $e');
      notifyListeners();
    }
  }

  Future<void> disposeAsync() async {
    try {
      await _cameraService.stop();
      _state = const CameraInitial();
    } catch (e) {
      _state = CameraError('Stop failed: $e');
    }
    _captureState = const CaptureIdle();
    _streamState = const StreamIdle();
  }

  @override
  void dispose() {
    disposeAsync();
    super.dispose();
  }
}
