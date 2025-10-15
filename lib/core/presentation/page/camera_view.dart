import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/presentation/provider/food_classifier_provider.dart';

import '../provider/camera_provider.dart';
import '../state/camera_state.dart';

class CameraView extends StatefulWidget {
  const CameraView({
    super.key,
  });

  @override
  State<CameraView> createState() => CameraViewState();
}

class CameraViewState extends State<CameraView> with WidgetsBindingObserver {
  late CameraProvider _provider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _provider = context.read<CameraProvider>();
    _provider.addListener(_onCameraReady);

    Future.microtask(() async {
      await _provider.startCamera();
    });
  }

  void _onCameraReady() {
    if (_provider.state is CameraReady) {
      _provider.startStream(
        context.read<ClassifierProvider>().startLiveClassify,
      );
    }
  }

  @override
  void dispose() {
    _provider.removeListener(_onCameraReady);
    _provider.disposeAsync();
    WidgetsBinding.instance.removeObserver(this);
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

  @override
  Widget build(BuildContext context) {
    return Consumer<CameraProvider>(
      builder: (context, provider, child) {
        return Stack(
          alignment: AlignmentGeometry.bottomCenter,
          children: [
            switch (provider.state) {
              CameraInitial() => const Center(
                child: Text('Stream paused'),
              ),
              CameraLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              CameraError(:final message) => Center(
                child: Text(message),
              ),
              CameraReady(:final controller) => SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox.fromSize(
                    size: controller.value.previewSize?.flipped,
                    child: CameraPreview(controller),
                  ),
                ),
              ),
            },
            if (child != null) child,
          ],
        );
      },
      child: Align(
        alignment: AlignmentGeometry.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.all(Radius.circular(20)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: StreamBuilder(
                stream: context.read<ClassifierProvider>().result,
                builder: (context, snapshot) {
                  final data = snapshot.data;
                  if (data == null) return SizedBox();
                  return Text(data);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
