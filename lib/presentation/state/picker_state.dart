import 'package:image_picker/image_picker.dart';

sealed class PickerState {
  const PickerState();
}

class PickerInitial extends PickerState {
  const PickerInitial();
}

class PickerLoading extends PickerState {
  const PickerLoading();
}

class PickerSuccess extends PickerState {
  final XFile file;
  const PickerSuccess(this.file);
}

class PickerCancelled extends PickerState {
  const PickerCancelled();
}

class PickerError extends PickerState {
  final String message;
  const PickerError(this.message);
}
