import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:what_the_food/core/data/service/image_picker_service.dart';
import 'package:what_the_food/core/presentation/state/image_state.dart';

class ImagePickerProvider extends ChangeNotifier {
  final ImagePickerService _pickerService;
  ImagePickerProvider(this._pickerService);

  ImageState _state = const ImageInitial();
  ImageState get state => _state;

  XFile? _imageFile;
  XFile? get imageFile => _imageFile;

  Future<void> pickFromCamera() async {
    _state = const ImageLoading();
    notifyListeners();
    try {
      final file = await _pickerService.pickFromCamera();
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
      final file = await _pickerService.pickFromGallery();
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
      final file = await _pickerService.cropImage(_imageFile!);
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
}
