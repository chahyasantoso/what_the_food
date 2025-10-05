import 'dart:isolate';

import 'package:flutter/services.dart';

sealed class IsolateMessage {}

final class InitialMessage<T> extends IsolateMessage {
  final SendPort mainSend;
  final RootIsolateToken? token;
  final T? data;
  InitialMessage(this.mainSend, this.token, this.data);
}

final class RequestMessage<T extends Object?> extends IsolateMessage {
  final T payload;
  final SendPort responseSend;
  RequestMessage(this.payload, this.responseSend);
}

final class ResponseMessage<T extends Object?> extends IsolateMessage {
  final T result;
  ResponseMessage(this.result);
}

final class ErrorMessage extends IsolateMessage {
  final String message;
  ErrorMessage(this.message);
}

final class CloseMessage extends IsolateMessage {}
