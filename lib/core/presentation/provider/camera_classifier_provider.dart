import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:what_the_food/core/data/service/camera_service.dart';
import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/core/data/service/image_adapter.dart';
import 'package:what_the_food/core/presentation/provider/classifier_notifier.dart';

import '../state/camera_state.dart';
import '../state/stream_state.dart';

class CameraClassifierProvider extends ClassifierNotifier {
  final CameraService _cameraService;

  CameraClassifierProvider(this._cameraService, super.foodClassifier);

  CameraState _cameraState = const CameraInitial();
  CameraState get cameraState => _cameraState;

  StreamState _streamState = const StreamIdle();
  StreamState get streamState => _streamState;

  ClassifyState _classifyState = ClassifyInitial();
  @override
  ClassifyState get classifyState => _classifyState;

  @override
  bool get isReady =>
      _cameraState is CameraReady && _streamState is StreamRunning;

  List<CameraDescription> _cameras = [];
  int _selected = 0;

  Future<void> init() async {
    _cameraState = const CameraLoading();
    notifyListeners();

    final isPermissionGranted = await _cameraService.ensurePermission();
    if (!isPermissionGranted) {
      _cameraState = const CameraError("Give permission to use camera");
      notifyListeners();
      return;
    }

    _cameras = await _cameraService.listCameras();
    _selected = _getBackCameraIndex();
  }

  int _getBackCameraIndex() {
    final index = _cameras.indexWhere(
      (cam) => cam.lensDirection == CameraLensDirection.back,
    );
    return index != -1 ? index : 0;
  }

  Future<void> startCamera({bool startStreaming = false}) async {
    if (_cameras.isEmpty) {
      _cameraState = const CameraError('No cameras to start');
      notifyListeners();
      return;
    }

    _cameraState = const CameraLoading();
    notifyListeners();
    try {
      final ctrl = await _cameraService.start(_cameras[_selected]);
      _cameraState = CameraReady(controller: ctrl);
      notifyListeners();
      if (startStreaming) {
        await startStream();
      }
    } catch (e) {
      _cameraState = CameraError('Start failed: $e');
      notifyListeners();
    }
  }

  Future<void> stopCamera() async {
    if (!_cameraService.isReady) return;

    _cameraState = const CameraLoading();
    notifyListeners();
    try {
      await _cameraService.stop();
      _cameraState = const CameraInitial();
      _streamState = const StreamIdle();
      notifyListeners();
    } catch (e) {
      _cameraState = CameraError('Stop failed: $e');
      notifyListeners();
    }
  }

  final _streamController =
      StreamController<List<ClassifierResult>>.broadcast();
  Stream<List<ClassifierResult>> get resultStream => _streamController.stream;

  bool _isBusy = false;
  Future<void> _classifyCameraImage(CameraImage cameraImage) async {
    if (_isBusy) return;
    _isBusy = true;

    try {
      final adapter = ImageAdapter.fromCameraImage(cameraImage);
      final result = await foodClassifier.classify(adapter.imageData);

      if (!_streamController.isClosed) _streamController.add(result);
      debugPrint('Doing classify in stream $result');
    } catch (e) {
      debugPrint('Classifier error ${e.toString()}');
      if (!_streamController.isClosed) _streamController.addError(e.toString());
    }

    _isBusy = false;
    return;
  }

  Future<void> startStream() async {
    if (_cameraState is! CameraReady || !_cameraService.isReady) return;
    if (_streamState is StreamStarting || _cameraService.isStreaming) return;

    _streamState = const StreamStarting();
    notifyListeners();
    try {
      await _cameraService.resumePreview();
      await _cameraService.startStream(_classifyCameraImage);
      _streamState = const StreamRunning();
      notifyListeners();
    } catch (e) {
      _streamState = StreamError('$e');
      notifyListeners();
    }
  }

  Future<void> stopStream() async {
    try {
      await _cameraService.pausePreview();
      await _cameraService.stopStream();
      _streamState = const StreamIdle();
      notifyListeners();
    } catch (e) {
      _streamState = StreamError('Failed to stop stream: $e');
      notifyListeners();
    }
  }

  @override
  Future<void> classify() async {
    _classifyState = ClassifyRunning();
    notifyListeners();

    try {
      await stopStream();
      final source = await _cameraService.capture();

      final adapter = await ImageAdapter.fromXFile(source);
      final result = await foodClassifier.classify(adapter.imageData);

      _classifyState = ClassifySuccess(source, result);
      notifyListeners();
    } catch (e) {
      _classifyState = ClassifyError(e.toString());
      notifyListeners();
    }
  }

  void cameraDispose() {
    _cameraService.stop();
    _cameraState = CameraInitial();
    _streamState = StreamIdle();
  }

  @override
  void dispose() {
    _streamController.close();
    cameraDispose();
    super.dispose();
  }
}
