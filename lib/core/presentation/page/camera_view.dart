import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/presentation/page/classifier_result_widget.dart';
import 'package:what_the_food/core/presentation/provider/camera_classifier_provider.dart';

import '../state/camera_state.dart';

class CameraView extends StatefulWidget {
  const CameraView({super.key});

  @override
  State<CameraView> createState() => CameraViewState();
}

class CameraViewState extends State<CameraView> with WidgetsBindingObserver {
  late CameraClassifierProvider _cameraProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _cameraProvider = context.read<CameraClassifierProvider>();
    Future.microtask(() async {
      await _cameraProvider.init();
      _cameraProvider.startCamera(startStreaming: true);
    });
  }

  @override
  void dispose() {
    _cameraProvider.cameraDispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _cameraProvider.stopCamera();
    } else if (state == AppLifecycleState.resumed) {
      _cameraProvider.startCamera(startStreaming: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _buildCameraPreview(),
        _buildResult(),
      ],
    );
  }

  Widget _buildCameraPreview() {
    return Selector<CameraClassifierProvider, CameraState>(
      selector: (context, provider) => provider.cameraState,
      builder: (context, cameraState, child) {
        return switch (cameraState) {
          CameraInitial() => const Center(
            child: Text('Stream paused'),
          ),
          CameraLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          CameraError(:final message) => Center(
            child: Text(message),
          ),
          CameraReady(:final controller) => Center(
            child: CameraPreview(controller),
          ),
        };
      },
    );
  }

  Widget _buildResult() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: StreamBuilder(
        stream: context.read<CameraClassifierProvider>().resultStream,
        builder: (context, snapshot) {
          final data = snapshot.data;
          if (data == null) return SizedBox();
          return ClassifierResultWidget(
            alignment: Alignment.bottomCenter,
            result: data,
          );
        },
      ),
    );
  }
}
