import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/presentation/page/camera_view.dart';
import 'package:what_the_food/core/presentation/state/capture_state.dart';
import 'package:what_the_food/core/presentation/state/stream_state.dart';

import '../provider/camera_provider.dart';

class CameraPage extends StatelessWidget {
  const CameraPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CameraView(
        onCaptureState: (state) {
          if (!context.mounted) return;
          if (state is CaptureSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Captured: ${state.file.path}')),
            );
          } else if (state is CaptureError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          } else {}
        },
        onStreamState: (state) {
          if (!context.mounted) return;
          if (state is StreamError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        onStream: (image) {
          debugPrint('Frame: ${image.format.group} ${image.planes.length}');
        },
        overlayBuilder: (context) {
          final provider = context.read<CameraProvider>();
          return Align(
            alignment: const Alignment(0, 0.9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FloatingActionButton(
                  heroTag: 'capture',
                  tooltip: 'Capture Image',
                  onPressed: provider.captureState is CaptureInProgress
                      ? null
                      : () => provider.capture(resumeStreamAfter: true),
                  child: const Icon(Icons.camera_alt_outlined),
                ),
                const SizedBox(width: 12),
                FloatingActionButton.small(
                  heroTag: 'start-stream',
                  tooltip: 'Start Stream',
                  onPressed: provider.streamState is StreamRunning
                      ? null
                      : provider.startStream,
                  child: const Icon(Icons.play_arrow),
                ),
                const SizedBox(width: 8),
                FloatingActionButton.small(
                  heroTag: 'stop-stream',
                  tooltip: 'Stop Stream',
                  onPressed: provider.streamState is StreamRunning
                      ? provider.stopStream
                      : null,
                  child: const Icon(Icons.stop),
                ),
                const SizedBox(width: 8),
                FloatingActionButton.small(
                  onPressed: provider.switchCamera,
                  child: const Icon(Icons.switch_camera),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
