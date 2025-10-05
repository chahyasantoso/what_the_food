import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/data/service/food_classification_service.dart';
import 'package:what_the_food/core/presentation/page/camera_view.dart';
import 'package:what_the_food/core/presentation/state/camera_state.dart';
import 'package:what_the_food/core/presentation/state/capture_state.dart';
import 'package:what_the_food/core/presentation/state/stream_state.dart';

import '../provider/camera_provider.dart';

class CameraPage extends StatelessWidget {
  const CameraPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisSize: MainAxisSize.max,
        children: [Expanded(child: CameraView(overlay: const CameraOverlay()))],
      ),
    );
  }
}

class CameraOverlay extends StatefulWidget {
  const CameraOverlay({super.key});

  @override
  State<CameraOverlay> createState() => _CameraOverlayState();
}

class _CameraOverlayState extends State<CameraOverlay> {
  late CameraProvider _provider;

  final FoodClassificationWorker _foodWorker = FoodClassificationWorker();

  @override
  void initState() {
    super.initState();
    _provider = context.read<CameraProvider>();
    _provider.addListener(_onCapture);
    _provider.addListener(_onStream);

    _foodWorker.init();
  }

  @override
  void dispose() {
    _provider.removeListener(_onCapture);
    _provider.removeListener(_onStream);
    _framesSub?.cancel();
    _foodWorker.close();
    super.dispose();
  }

  void _onCapture() {
    final captureState = _provider.captureState;
    if (captureState is CaptureError) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(captureState.message)));
    }
    if (captureState is CaptureSuccess) {
      _provider.resetCaptureState();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Captured: ${captureState.file.path}')),
      );
    }
  }

  StreamSubscription<CameraImage>? _framesSub;

  void _onStream() {
    final streamState = _provider.streamState;
    if (streamState is StreamRunning) {
      debugPrint('Stream running...');
      _framesSub ??= streamState.frames.listen((frameImage) async {
        final result = await _foodWorker.inferCameraImage(frameImage);
        debugPrint('Classification result: $result');
      });
    } else {
      _framesSub?.cancel();
      _framesSub = null;
      // await _foodWorker.close();
    }
    if (streamState is StreamStarting) {
    } else if (streamState is StreamIdle) {
      _foodWorker.close();
    } else if (streamState is StreamError) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(streamState.message)));
    }
  }

  void _startStream() async {
    await _foodWorker.start();
    await _provider.startStream();
  }

  void _stopStream() async {
    await _provider.stopStream();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CameraProvider>();
    final isCameraReady = provider.state is CameraReady;
    final isCaptureInProgress =
        isCameraReady && provider.captureState is CaptureInProgress;
    final isStreamRunning =
        isCameraReady && provider.streamState is StreamRunning;

    return Align(
      alignment: const Alignment(0, 0.9),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'capture',
            tooltip: 'Capture Image',
            onPressed: isCaptureInProgress
                ? null
                : () => provider.capture(resumeStreamAfter: true),
            child: const Icon(Icons.camera_alt_outlined),
          ),
          const SizedBox(width: 12),
          FloatingActionButton.small(
            heroTag: 'start-stream',
            tooltip: 'Start Stream',
            onPressed: isStreamRunning ? null : _startStream,
            child: const Icon(Icons.play_arrow),
          ),
          const SizedBox(width: 8),
          FloatingActionButton.small(
            heroTag: 'stop-stream',
            tooltip: 'Stop Stream',
            onPressed: isStreamRunning ? _stopStream : null,
            child: const Icon(Icons.stop),
          ),
          const SizedBox(width: 8),
          FloatingActionButton.small(
            onPressed: isCameraReady ? provider.switchCamera : null,
            child: const Icon(Icons.switch_camera),
          ),
        ],
      ),
    );
  }
}
