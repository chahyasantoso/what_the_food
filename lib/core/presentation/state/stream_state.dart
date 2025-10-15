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
  const StreamRunning();
}

class StreamError extends StreamState {
  final String message;
  const StreamError(this.message);
}
