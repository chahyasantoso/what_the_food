import 'dart:async';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:what_the_food/core/data/service/isolate_message.dart';

typedef WorkerEntrypoint = void Function(InitialMessage init);

class IsolateService<I, O> {
  final WorkerEntrypoint entry;

  IsolateService({required this.entry});

  Isolate? _isolate;
  ReceivePort? _mainRecv;
  SendPort? _workerSend;

  Future<void> init<T>(T initData) async {
    if (_isolate != null) return;

    final mainRecv = ReceivePort();
    _mainRecv = mainRecv;

    _isolate = await Isolate.spawn(
      entry,
      InitialMessage(mainRecv.sendPort, RootIsolateToken.instance, initData),
      errorsAreFatal: true,
    );

    // listen message pertama berupa alamat pengiriman worker (sendport)
    _workerSend = await mainRecv.first as SendPort;
  }

  Future<O> send(I data) async {
    final workerSend = _workerSend;
    if (workerSend == null) {
      throw StateError('IsolateService has not been started');
    }

    //kirim data beserta alamat pengiriman (sendport) untuk diproses di worker
    final responseRecv = ReceivePort();
    workerSend.send(RequestMessage<I>(data, responseRecv.sendPort));

    try {
      // listen message pertama dari response receiver
      final message = await responseRecv.first;
      return switch (message) {
        ResponseMessage<O>(:final result) => result,
        ErrorMessage(:final message) => throw StateError(message),
        _ => throw StateError(
          'Unexpected message type: ${message.runtimeType}',
        ),
      };
    } finally {
      responseRecv.close();
    }
  }

  Future<void> dispose() async {
    _workerSend?.send(CloseMessage());
    _mainRecv?.close();

    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _mainRecv = null;
    _workerSend = null;
  }

  // helper buat build entry point isolate
  static void buildEntry<I extends Object?, O extends Object?>(
    SendPort mainSend, {
    required FutureOr<O> Function(I payload) onMessage,
    FutureOr<void> Function()? onClose,
  }) async {
    final recv = ReceivePort();

    // kirim alamat pengiriman worker ini (recv.sendport) ke main
    mainSend.send(recv.sendPort);

    // listen message dari receiver
    await for (final msg in recv) {
      switch (msg) {
        case RequestMessage<I>(:final data, :final responseSend):
          try {
            final result = await onMessage(data);
            responseSend.send(ResponseMessage<O>(result));
          } catch (e) {
            responseSend.send(ErrorMessage(e.toString()));
          }
        case CloseMessage():
          await onClose?.call();
          recv.close();
      }
    }
  }

  static void initToken(RootIsolateToken? token) {
    if (token != null) {
      BackgroundIsolateBinaryMessenger.ensureInitialized(token);
    }
  }
}
