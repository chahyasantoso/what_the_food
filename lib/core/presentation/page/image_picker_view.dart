import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/presentation/provider/image_picker_provider.dart';

class ImagePickerView extends StatefulWidget {
  const ImagePickerView({super.key});

  @override
  State<ImagePickerView> createState() => _ImagePickerViewState();
}

class _ImagePickerViewState extends State<ImagePickerView> {
  late ImagePickerProvider _pickerProvider;

  @override
  void initState() {
    super.initState();
    _pickerProvider = context.read<ImagePickerProvider>();
  }

  Widget _buildImage() {
    final imageFile = _pickerProvider.imageFile;
    if (imageFile == null) {
      return Center(child: Text("Please select image using buttons below"));
    }
    return Center(
      child: Image.file(
        File(imageFile.path),
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildButtons() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.filledTonal(
            onPressed: _pickerProvider.pickFromGallery,
            icon: const Icon(Icons.image_outlined),
          ),
          IconButton.filledTonal(
            onPressed: _pickerProvider.pickFromCamera,
            icon: const Icon(Icons.camera_alt_outlined),
          ),
          IconButton.filledTonal(
            onPressed: _pickerProvider.imageFile == null
                ? null
                : _pickerProvider.cropImage,
            icon: const Icon(Icons.crop_free),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageFile = context.watch<ImagePickerProvider>().state;
    return Stack(
      alignment: AlignmentGeometry.bottomCenter,
      children: [
        _buildImage(),
        _buildButtons(),
      ],
    );
  }
}
