import 'dart:isolate';

import 'package:flutter/services.dart';

sealed class IsolateMessage {}

final class InitialMessage<T> extends IsolateMessage {
  final SendPort initSend;
  final RootIsolateToken? token;
  final T? data;
  InitialMessage(this.initSend, this.token, this.data);
}

final class RequestMessage<T> extends IsolateMessage {
  final T data;
  final SendPort requestSend;
  RequestMessage(this.data, this.requestSend);
}

final class ResponseMessage<T> extends IsolateMessage {
  final T result;
  ResponseMessage(this.result);
}

final class ErrorMessage extends IsolateMessage {
  final String message;
  ErrorMessage(this.message);
}

final class CloseMessage extends IsolateMessage {}
