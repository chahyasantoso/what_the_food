import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/core/presentation/page/camera_view.dart';
import 'package:what_the_food/core/presentation/page/detail_page.dart';
import 'package:what_the_food/core/presentation/page/gallery_view.dart';
import 'package:what_the_food/core/presentation/provider/camera_classifier_provider.dart';
import 'package:what_the_food/core/presentation/provider/classifier_notifier.dart';
import 'package:what_the_food/core/presentation/provider/gallery_classifier_provider.dart';
import 'package:what_the_food/core/presentation/provider/home_page_provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HomePageProvider>();

    return ChangeNotifierProvider<ClassifierNotifier>.value(
      value: provider.liveStreamEnabled
          ? context.read<CameraClassifierProvider>()
          : context.read<GalleryClassifierProvider>(),
      child: HomeView(),
    );
  }
}

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  Widget build(BuildContext context) {
    final homeProvider = context.watch<HomePageProvider>();
    final classifierProvider = context.watch<ClassifierNotifier>();

    final isReady = classifierProvider.isReady;
    final isBusy = classifierProvider.isBusy;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 600;

          return Stack(
            alignment: isWide
                ? AlignmentGeometry.centerRight
                : AlignmentGeometry.bottomCenter,
            children: [
              SizedBox.expand(
                child: Lottie.asset(
                  'assets/gradient_6.json',
                  fit: BoxFit.cover,
                  repeat: true,
                  //animate: false,
                ),
              ),
              ClassifierView(
                isWide: isWide,
                child: homeProvider.liveStreamEnabled
                    ? CameraView()
                    : GalleryView(),
              ),

              ClassifierButtons(
                isWide: isWide,
                isStreamEnabled: homeProvider.liveStreamEnabled,
                onStreamEnabled: homeProvider.toggleLiveStream,
                onClassify: !isReady || isBusy ? null : _classify,
              ),

              if (isBusy)
                Center(
                  child: CircularProgressIndicator(),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _classify() async {
    final classifierProvider = context.read<ClassifierNotifier>();

    await classifierProvider.classify();
    if (!mounted) return;

    switch (classifierProvider.classifyState) {
      case ClassifySuccess(:final source, :final result):
        if (result.isEmpty) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(
            SnackBar(content: Text('No classification result found')),
          );
        } else {
          await showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (context) {
              return ClassifierDetailSheet(
                source: source,
                classifierResult: result.first,
              );
            },
          );
        }

        if (classifierProvider is CameraClassifierProvider) {
          classifierProvider.startStream();
        }

      case ClassifyError(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );

      default:
        break;
    }
  }
}

class ClassifierDetailSheet extends StatelessWidget {
  final XFile source;
  final ClassifierResult classifierResult;
  const ClassifierDetailSheet({
    super.key,
    required this.source,
    required this.classifierResult,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.25,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: Container(
                  height: 5,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Expanded(
                child: DetailPage(
                  source: source,
                  classifierResult: classifierResult,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ClassifierView extends StatelessWidget {
  final bool isWide;
  final Widget child;

  const ClassifierView({
    super.key,
    required this.isWide,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: isWide ? 0 : 100,
        right: isWide ? 100 : 0,
      ),
      child: ClipRRect(
        borderRadius: BorderRadiusGeometry.all(Radius.circular(20)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ColorScheme.of(context).shadow.withAlpha(50),
          ),
          child: child,
        ),
      ),
    );
  }
}

class ClassifierButtons extends StatelessWidget {
  final bool isWide;
  final bool isStreamEnabled;
  final VoidCallback? onStreamEnabled;
  final VoidCallback? onClassify;

  const ClassifierButtons({
    super.key,
    required this.isWide,
    this.isStreamEnabled = false,
    this.onStreamEnabled,
    this.onClassify,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Flex(
        mainAxisSize: MainAxisSize.min,
        direction: isWide ? Axis.vertical : Axis.horizontal,
        spacing: 16,
        children: [
          IconButton.filled(
            constraints: const BoxConstraints(minWidth: 64, minHeight: 64),
            iconSize: 32,
            onPressed: onStreamEnabled,
            isSelected: isStreamEnabled,
            icon: const Icon(Icons.videocam_outlined),
            selectedIcon: const Icon(Icons.videocam_off_outlined),
          ),

          IconButton.filled(
            constraints: const BoxConstraints(minWidth: 64, minHeight: 64),
            iconSize: 32,
            onPressed: onClassify,
            icon: const Icon(Icons.search_outlined),
          ),
        ],
      ),
    );
  }
}
