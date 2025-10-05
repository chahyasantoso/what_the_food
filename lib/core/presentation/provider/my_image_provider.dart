import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:what_the_food/core/data/service/image_service.dart';
import 'package:what_the_food/core/presentation/state/image_state.dart';

class MyImageProvider extends ChangeNotifier {
  final ImageService _imageService;
  MyImageProvider(this._imageService);

  ImageState _state = const ImageInitial();
  ImageState get state => _state;

  XFile? _imageFile;
  XFile? get imageFile => _imageFile;

  Future<void> pickFromCamera() async {
    _state = const ImageLoading();
    notifyListeners();
    try {
      final XFile? file = await _imageService.pickFromCamera();
      if (file != null) {
        _imageFile = file;
        _state = ImageSuccess(file);
      } else {
        _state = const ImageCancelled();
      }
      notifyListeners();
    } catch (e) {
      _state = ImageError('$e');
      notifyListeners();
    }
  }

  Future<void> pickFromGallery() async {
    _state = const ImageLoading();
    notifyListeners();
    try {
      final XFile? file = await _imageService.pickFromGallery();
      if (file != null) {
        _imageFile = file;
        _state = ImageSuccess(file);
      } else {
        _state = const ImageCancelled();
      }
      notifyListeners();
    } catch (e) {
      _state = ImageError('$e');
      notifyListeners();
    }
  }

  Future<void> cropImage() async {
    if (_imageFile == null) return;

    _state = const ImageLoading();
    notifyListeners();
    try {
      final croppedFile = await _imageService.cropImage(_imageFile!);
      if (croppedFile != null) {
        _imageFile = XFile(croppedFile.path);
        if (_imageFile == null) {
          throw StateError('Cropped file is null');
        }
        _state = ImageSuccess(_imageFile!);
      } else {
        _state = const ImageCancelled();
      }
      notifyListeners();
    } catch (e) {
      _state = ImageError('$e');
      notifyListeners();
    }
  }
}
