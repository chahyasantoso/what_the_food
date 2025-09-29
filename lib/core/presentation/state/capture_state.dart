import 'package:camera/camera.dart';

sealed class CaptureState {
  const CaptureState();
}

class CaptureIdle extends CaptureState {
  const CaptureIdle();
}

class CaptureInProgress extends CaptureState {
  const CaptureInProgress();
}

class CaptureSuccess extends CaptureState {
  final XFile file;
  const CaptureSuccess(this.file);
}

class CaptureError extends CaptureState {
  final String message;
  const CaptureError(this.message);
}
