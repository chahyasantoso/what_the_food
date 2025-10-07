import 'dart:async';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:what_the_food/core/data/service/isolate_message.dart';

class IsolateService<I, O, T> {
  final void Function(InitialMessage<T>) entry;

  IsolateService({required this.entry});

  Isolate? _isolate;
  SendPort? _workerSend;
  ReceivePort? _exitRecv;

  Future<void> init([T? initData]) async {
    if (_workerSend != null) return;

    final initRecv = ReceivePort();
    final exitRecv = ReceivePort();
    _exitRecv = exitRecv;

    _isolate = await Isolate.spawn(
      entry,
      InitialMessage<T>(
        initRecv.sendPort,
        RootIsolateToken.instance,
        initData,
      ),
      onExit: exitRecv.sendPort,
      errorsAreFatal: true,
    );

    // listen pesan pertama dari initRecv (alamat worker)
    _workerSend = await initRecv.first as SendPort;
    initRecv.close();

    exitRecv.listen((_) async {
      exitRecv.close();
      _workerSend = null;
      _isolate = null;
      _exitRecv = null;
    });
  }

  Future<O> send(I data) async {
    final workerSend = _workerSend;
    if (workerSend == null) throw StateError("No worker address");

    final requestRecv = ReceivePort();
    workerSend.send(RequestMessage<I>(data, requestRecv.sendPort));

    try {
      final message = await requestRecv.first;
      return switch (message) {
        ResponseMessage<O>(:final result) => result,
        ErrorMessage(:final message) => throw StateError(message),
        _ => throw StateError(
          'Unexpected message type: ${message.runtimeType}',
        ),
      };
    } finally {
      requestRecv.close();
    }
  }

  Future<void> dispose() async {
    _workerSend?.send(CloseMessage());
    _exitRecv?.close();
    _isolate?.kill(priority: Isolate.immediate);

    _isolate = null;
    _workerSend = null;
    _exitRecv = null;
  }

  // helper buat build entry point isolate
  static void buildEntry<I, O>(
    SendPort initSend, {
    required FutureOr<O> Function(I) onMessage,
    FutureOr<void> Function()? onClose,
  }) async {
    //buka receive port dan kirim alamat worker
    final recv = ReceivePort();
    initSend.send(recv.sendPort);

    // listen message dari receiver
    await for (final msg in recv) {
      switch (msg) {
        case RequestMessage<I>(:final data, :final requestSend):
          try {
            final result = await onMessage(data);
            requestSend.send(ResponseMessage<O>(result));
          } catch (e) {
            requestSend.send(ErrorMessage(e.toString()));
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
