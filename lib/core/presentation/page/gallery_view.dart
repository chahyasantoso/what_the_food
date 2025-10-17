import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/gallery_classifier_provider.dart';

class GalleryView extends StatefulWidget {
  const GalleryView({super.key});

  @override
  State<GalleryView> createState() => _GalleryViewState();
}

class _GalleryViewState extends State<GalleryView> {
  Widget _buildImage() {
    return Consumer<GalleryClassifierProvider>(
      builder: (context, provider, child) {
        final imageFile = provider.imageFile;
        if (imageFile == null) {
          return Center(child: Text("Please select image using buttons below"));
        }
        return Center(
          child: Image.file(
            File(imageFile.path),
            fit: BoxFit.cover,
          ),
        );
      },
    );
  }

  Widget _buildButtons() {
    final galleryProvider = context.read<GalleryClassifierProvider>();

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.filledTonal(
            onPressed: galleryProvider.pickFromGallery,
            icon: const Icon(Icons.image_outlined),
          ),
          IconButton.filledTonal(
            onPressed: galleryProvider.pickFromCamera,
            icon: const Icon(Icons.camera_alt_outlined),
          ),
          IconButton.filledTonal(
            onPressed: galleryProvider.imageFile == null
                ? null
                : galleryProvider.cropImage,
            icon: const Icon(Icons.crop_free),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: AlignmentGeometry.bottomCenter,
      children: [
        _buildImage(),
        _buildButtons(),
      ],
    );
  }
}
