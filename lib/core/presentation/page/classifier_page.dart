import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/data/service/image_adapter.dart';
import 'package:what_the_food/core/presentation/page/camera_view.dart';
import 'package:what_the_food/core/presentation/page/detail_page.dart';
import 'package:what_the_food/core/presentation/page/image_picker_view.dart';
import 'package:what_the_food/core/presentation/provider/food_classifier_provider.dart';
import 'package:what_the_food/core/presentation/provider/image_picker_provider.dart';

class ClassifierPage extends StatefulWidget {
  const ClassifierPage({super.key});

  @override
  State<ClassifierPage> createState() => _ClassifierPageState();
}

class _ClassifierPageState extends State<ClassifierPage> {
  List<Widget> viewWidgets = [
    ImagePickerView(),
    CameraView(),
  ];
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassifierProvider>();
    final isBusy = provider.state is ClassifierRunning;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 600;

          return Stack(
            alignment: isWide
                ? AlignmentGeometry.centerRight
                : AlignmentGeometry.bottomCenter,
            children: [
              ViewWrapper(
                isWide: isWide,
                child: viewWidgets[selected],
              ),
              ClassifierButtons(
                isWide: isWide,
                onStream: () {
                  setState(() {
                    if (selected == 0) {
                      selected = 1;
                    } else {
                      selected = 0;
                    }
                  });
                },
                onClassify: isBusy
                    ? null
                    : () async {
                        final file = context
                            .read<ImagePickerProvider>()
                            .imageFile;
                        if (file == null) return;

                        final adapter = await ImageAdapter.fromXFile(file);
                        await provider.classify(adapter.data);
                        final state = provider.state;
                        if (state is ClassifierSuccess) {
                          //show bottom sheet
                          final result = state.result[0].label;
                          // _showDraggableScrollableSheet();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  DetailPage(foodQuery: result),
                            ),
                          );
                        }
                      },
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDraggableScrollableSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.4,
          minChildSize: 0.25,
          maxChildSize: 0.9,
          expand: false,
          builder: (BuildContext context, ScrollController scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: Column(
                children: <Widget>[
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
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: 50,
                      itemBuilder: (BuildContext context, int index) {
                        return ListTile(
                          title: Text('Snappable Item $index'),
                          subtitle: Text(
                            'Current size: ${MediaQuery.of(context).size.height * 0.4}',
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class ViewWrapper extends StatelessWidget {
  final bool isWide;
  final Widget child;

  const ViewWrapper({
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
            color: ColorScheme.of(context).outlineVariant,
          ),
          child: child,
        ),
      ),
    );
  }
}

class ClassifierButtons extends StatelessWidget {
  final bool isWide;
  final VoidCallback? onStream;
  final VoidCallback? onClassify;

  const ClassifierButtons({
    super.key,
    required this.isWide,
    this.onStream,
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
            onPressed: onStream,
            icon: const Icon(Icons.video_camera_back_outlined),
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
