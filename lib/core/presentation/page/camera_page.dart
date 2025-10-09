import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/presentation/page/camera_view.dart';
import 'package:what_the_food/core/presentation/provider/food_classifier_provider.dart';
import 'package:what_the_food/core/presentation/state/camera_state.dart';
import 'package:what_the_food/core/presentation/state/capture_state.dart';
import 'package:what_the_food/core/presentation/state/stream_state.dart';

import '../provider/camera_provider.dart';

class CameraPage extends StatelessWidget {
  const CameraPage({super.key});

  @override
  Widget build(BuildContext context) {
    final result = context.select<FoodClassifierProvider, String?>(
      (provider) => provider.topResult,
    );
    return Scaffold(
      body: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          Expanded(
            child: CameraView(
              overlay: const CameraOverlay(),
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 100,
            child: Center(
              child: (result == null) ? SizedBox() : Text(result),
            ),
          ),
        ],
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
  late FoodClassifierProvider _foodClassifier;

  @override
  void initState() {
    super.initState();
    _provider = context.read<CameraProvider>();
    _foodClassifier = context.read<FoodClassifierProvider>();

    _provider.addListener(_onCapture);
    _provider.addListener(_onStream);
  }

  @override
  void dispose() {
    _provider.removeListener(_onCapture);
    _provider.removeListener(_onStream);
    _foodClassifier.dispose();
    super.dispose();
  }

  void _onCapture() {
    final captureState = _provider.captureState;
    if (captureState is CaptureError) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(captureState.message)));
    } else if (captureState is CaptureSuccess) {
      _provider.resetCaptureState();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Captured: ${captureState.file.path}')),
      );
    }
  }

  void _onStream() async {
    final streamState = _provider.streamState;
    _foodClassifier.stopLiveClassify();

    if (streamState is StreamError) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(streamState.message)));
    } else if (streamState is StreamRunning) {
      _foodClassifier.startLiveClassify(streamState.frames);
    }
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
            onPressed: isCaptureInProgress ? null : () => provider.capture(),
            child: const Icon(Icons.camera_alt_outlined),
          ),
          const SizedBox(width: 12),
          FloatingActionButton.small(
            heroTag: 'start-stream',
            tooltip: 'Start Stream',
            onPressed: isStreamRunning ? null : provider.startStream,
            child: const Icon(Icons.play_arrow),
          ),
          const SizedBox(width: 8),
          FloatingActionButton.small(
            heroTag: 'stop-stream',
            tooltip: 'Stop Stream',
            onPressed: isStreamRunning ? provider.stopStream : null,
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
