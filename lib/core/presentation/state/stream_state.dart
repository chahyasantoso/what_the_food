import 'package:camera/camera.dart';

sealed class StreamState {
  const StreamState();
}

class StreamIdle extends StreamState {
  const StreamIdle();
}

class StreamStarting extends StreamState {
  const StreamStarting();
}

class StreamRunning extends StreamState {
  final Stream<CameraImage> frames;
  const StreamRunning(this.frames);
}

class StreamError extends StreamState {
  final String message;
  const StreamError(this.message);
}
