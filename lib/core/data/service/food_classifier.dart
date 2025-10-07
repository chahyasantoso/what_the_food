import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/core/data/service/classifier_service.dart';
import 'package:what_the_food/core/data/utils/image_utils.dart';

class FoodClassifier {
  static final modelPath = 'assets/mobilenet.tflite';
  static final labelsPath = 'assets/labels.txt';

  FoodClassifier({
    required ClassifierService service,
  }) : _service = service;

  final ClassifierService _service;

  Future<List<ClassifierResult>> classify(CameraImage image) async {
    final input = _preprocess(image, _service);
    final output = Uint8List(
      _service.outputTensor.shape.reduce((a, b) => a * b),
    );

    _service.interpreter.run(input, output);
    return _postprocess(output, _service);
  }

  Uint8List _preprocess(
    CameraImage cameraImage,
    ClassifierService model,
  ) {
    final image = ImageUtils.convertCameraImage(cameraImage);

    final height = model.inputTensor.shape[1];
    final width = model.inputTensor.shape[2];
    final resized = img.copyResize(image!, width: width, height: height);

    return resized.getBytes(order: img.ChannelOrder.rgb);
  }

  List<ClassifierResult> _postprocess(
    Uint8List output,
    ClassifierService model,
  ) {
    final tensor = model.outputTensor;
    final scale = tensor.params.scale;
    final zero = tensor.params.zeroPoint;

    final results = List<ClassifierResult>.generate(output.length, (i) {
      final score = (output[i] - zero) * scale;
      return ClassifierResult(model.labels[i], score);
    });

    results.removeWhere((res) => res.score == zero);
    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  void dispose() {
    _service.dispose();
  }
}
