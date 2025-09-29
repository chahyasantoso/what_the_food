import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/data/camera_service.dart';
import 'package:what_the_food/core/presentation/state/capture_state.dart';
import 'package:what_the_food/core/presentation/state/stream_state.dart';

import '../provider/camera_provider.dart';
import '../state/camera_state.dart';

class CameraView extends StatelessWidget {
  final void Function(CaptureState)? onCaptureState;
  final void Function(StreamState)? onStreamState;
  final void Function(CameraImage)? onStream;
  final Widget Function(BuildContext)? overlayBuilder;

  const CameraView({
    super.key,
    this.onCaptureState,
    this.onStreamState,
    this.onStream,
    this.overlayBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CameraProvider(CameraService())..init(),
      child: _CameraViewBody(
        key: key,
        onCaptureState: onCaptureState,
        onStreamState: onStreamState,
        onStream: onStream,
        overlayBuilder: overlayBuilder,
      ),
    );
  }
}

class _CameraViewBody extends StatefulWidget {
  final void Function(CaptureState)? onCaptureState;
  final void Function(StreamState)? onStreamState;
  final void Function(CameraImage)? onStream;
  final Widget Function(BuildContext)? overlayBuilder;

  const _CameraViewBody({
    super.key,
    this.onCaptureState,
    this.onStreamState,
    this.onStream,
    this.overlayBuilder,
  });

  @override
  State<_CameraViewBody> createState() => _CameraViewBodyState();
}

class _CameraViewBodyState extends State<_CameraViewBody>
    with WidgetsBindingObserver {
  StreamSubscription<CameraImage>? _framesSub;
  late CameraProvider _provider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<CameraProvider>().addListener(_onStateChange);
  }

  @override
  void didChangeDependencies() {
    _provider = context.read<CameraProvider>();
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _provider.removeListener(_onStateChange);
    _framesSub?.cancel();
    _provider.disposeAsync();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _provider.stopCamera();
    } else if (state == AppLifecycleState.resumed) {
      _provider.startCamera();
    }
  }

  CaptureState? _lastCaptureState;
  StreamState? _lastStreamState;

  void _onStateChange() {
    final captureState = _provider.captureState;
    if (captureState != _lastCaptureState) {
      _lastCaptureState = captureState;
      widget.onCaptureState?.call(captureState);
    }

    final streamState = _provider.streamState;
    if (streamState != _lastStreamState) {
      _lastStreamState = streamState;
      widget.onStreamState?.call(streamState);

      if (streamState is StreamRunning) {
        _framesSub?.cancel();
        _framesSub = streamState.frames.listen((frameImage) {
          widget.onStream?.call(frameImage);
        });
      } else {
        _framesSub?.cancel();
        _framesSub = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CameraProvider>(
      builder: (context, provider, child) {
        return switch (provider.state) {
          CameraInitial() => const Center(child: Text('Camera inactive')),
          CameraLoading() => const Center(child: CircularProgressIndicator()),
          CameraError(:final message) => Center(child: Text(message)),
          CameraReady(:final controller) => Stack(
            alignment: Alignment.center,
            children: [
              CameraPreview(controller),
              widget.overlayBuilder?.call(context) ?? const SizedBox.shrink(),
            ],
          ),
        };
      },
    );
  }
}
