import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/presentation/provider/my_image_provider.dart';
import 'package:what_the_food/core/presentation/state/image_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final MyImageProvider _provider;
  @override
  void initState() {
    super.initState();
    _provider = context.read<MyImageProvider>();
    _provider.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _provider.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    final state = _provider.state;
    if (state is ImageError) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MyImageProvider>();
    final imageFile = provider.imageFile;
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        alignment: Alignment.bottomRight,
        children: [
          ImageView(imageFile: imageFile),
          Padding(padding: const EdgeInsets.all(16), child: HomePageButtons()),
        ],
      ),
    );
  }
}

class HomePageButtons extends StatelessWidget {
  const HomePageButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MyImageProvider>();
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        FloatingActionButton.small(
          tooltip: 'Pick image from gallery',
          onPressed: provider.pickFromGallery,
          child: const Icon(Icons.image_outlined),
        ),
        FloatingActionButton.small(
          tooltip: 'Pick image from camera',
          onPressed: provider.pickFromCamera,
          child: const Icon(Icons.camera_alt_outlined),
        ),
        FloatingActionButton.small(
          tooltip: 'Crop image',
          onPressed: provider.cropImage,
          child: const Icon(Icons.crop_free_outlined),
        ),
        FloatingActionButton.large(
          tooltip: 'Inference',
          onPressed: null,
          child: const Icon(Icons.search_outlined),
        ),
      ],
    );
  }
}

class ImageView extends StatelessWidget {
  final XFile? imageFile;
  const ImageView({super.key, this.imageFile});

  @override
  Widget build(BuildContext context) {
    final file = imageFile;

    return Center(
      child: file == null
          ? const Text('No image selected.')
          : Image.file(File(file.path), fit: BoxFit.contain),
    );
  }
}
