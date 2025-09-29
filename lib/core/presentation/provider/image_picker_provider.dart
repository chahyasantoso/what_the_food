import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:what_the_food/core/data/image_picker_service.dart';

sealed class ImagePickerState {
  const ImagePickerState();
}

class ImagePickerInitial extends ImagePickerState {
  const ImagePickerInitial();
}

class ImagePickerLoading extends ImagePickerState {
  const ImagePickerLoading();
}

class ImagePickerSuccess extends ImagePickerState {
  final XFile file;
  const ImagePickerSuccess(this.file);
}

class ImagePickerCancelled extends ImagePickerState {
  const ImagePickerCancelled();
}

class ImagePickerError extends ImagePickerState {
  final String message;
  const ImagePickerError(this.message);
}

class ImagePickerProvider extends ChangeNotifier {
  ImagePickerProvider(this._imagePickerService);

  final ImagePickerService _imagePickerService;

  ImagePickerState _state = const ImagePickerInitial();
  ImagePickerState get state => _state;

  Future<void> pickFromCamera() =>
      _pickImage(_imagePickerService.pickFromCamera);

  Future<void> pickFromGallery() =>
      _pickImage(_imagePickerService.pickFromGallery);

  Future<void> _pickImage(Future<XFile?> Function() picker) async {
    _state = const ImagePickerLoading();
    notifyListeners();

    try {
      final XFile? file = await picker();
      if (file == null) {
        _state = const ImagePickerCancelled();
      } else {
        _state = ImagePickerSuccess(file);
      }
    } catch (e) {
      _state = ImagePickerError('$e');
    }

    notifyListeners();
  }

  void reset() {
    _state = const ImagePickerInitial();
    notifyListeners();
  }
}
