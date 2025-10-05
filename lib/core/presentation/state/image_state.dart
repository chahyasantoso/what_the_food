import 'package:image_picker/image_picker.dart';

sealed class ImageState {
  const ImageState();
}

class ImageInitial extends ImageState {
  const ImageInitial();
}

class ImageLoading extends ImageState {
  const ImageLoading();
}

class ImageSuccess extends ImageState {
  final XFile file;
  const ImageSuccess(this.file);
}

class ImageCancelled extends ImageState {
  const ImageCancelled();
}

class ImageError extends ImageState {
  final String message;
  const ImageError(this.message);
}
