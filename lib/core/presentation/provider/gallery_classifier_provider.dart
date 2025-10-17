import 'package:image_picker/image_picker.dart';
import 'package:what_the_food/core/data/service/image_adapter.dart';
import 'package:what_the_food/core/data/service/image_picker_service.dart';
import 'package:what_the_food/core/presentation/provider/classifier_notifier.dart';
import 'package:what_the_food/core/presentation/state/picker_state.dart';

class GalleryClassifierProvider extends ClassifierNotifier {
  final ImagePickerService _pickerService;

  GalleryClassifierProvider(this._pickerService, super.foodClassifier);

  XFile? _imageFile;
  XFile? get imageFile => _imageFile;

  PickerState _pickerState = const PickerInitial();
  PickerState get pickerState => _pickerState;

  ClassifyState _classifyState = ClassifyInitial();
  @override
  ClassifyState get classifyState => _classifyState;

  @override
  bool get isReady => _imageFile != null;

  Future<void> pickFromCamera() async {
    _pickerState = const PickerLoading();
    notifyListeners();
    try {
      final file = await _pickerService.pickFromCamera();
      if (file != null) {
        _imageFile = file;
        _pickerState = PickerSuccess(file);
      } else {
        _pickerState = const PickerCancelled();
      }
      notifyListeners();
    } catch (e) {
      _pickerState = PickerError('$e');
      notifyListeners();
    }
  }

  Future<void> pickFromGallery() async {
    _pickerState = const PickerLoading();
    notifyListeners();
    try {
      final file = await _pickerService.pickFromGallery();
      if (file != null) {
        _imageFile = file;
        _pickerState = PickerSuccess(file);
      } else {
        _pickerState = const PickerCancelled();
      }
      notifyListeners();
    } catch (e) {
      _pickerState = PickerError('$e');
      notifyListeners();
    }
  }

  Future<void> cropImage() async {
    if (_imageFile == null) return;

    _pickerState = const PickerLoading();
    notifyListeners();
    try {
      final file = await _pickerService.cropImage(_imageFile!);
      if (file != null) {
        _imageFile = file;
        _pickerState = PickerSuccess(file);
      } else {
        _pickerState = const PickerCancelled();
      }
      notifyListeners();
    } catch (e) {
      _pickerState = PickerError('$e');
      notifyListeners();
    }
  }

  @override
  Future<void> classify() async {
    final imageFile = _imageFile;
    if (imageFile == null) return;

    _classifyState = ClassifyRunning();
    notifyListeners();

    try {
      final adapter = await ImageAdapter.fromXFile(imageFile);
      final imageData = adapter.data;

      final result = await foodClassifier.classify(imageData);
      final label = result[0].label;

      _classifyState = ClassifySuccess(label);
      notifyListeners();
    } catch (e) {
      _classifyState = ClassifyError(e.toString());
      notifyListeners();
    }
  }
}
