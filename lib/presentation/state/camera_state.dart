import 'package:camera/camera.dart';

sealed class CameraState {
  const CameraState();
}

class CameraInitial extends CameraState {
  const CameraInitial();
}

class CameraLoading extends CameraState {
  const CameraLoading();
}

class CameraError extends CameraState {
  final String message;
  const CameraError(this.message);
}

class CameraReady extends CameraState {
  final CameraController controller;
  const CameraReady({required this.controller});
}
