import 'package:what_the_food/core/data/service/image_adapter.dart';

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
  final Stream<ImageData> frames;
  const StreamRunning(this.frames);
}

class StreamError extends StreamState {
  final String message;
  const StreamError(this.message);
}
