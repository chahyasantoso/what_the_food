import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:what_the_food/core/data/service/classifier_model.dart';
import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/core/data/service/image_adapter.dart';

class FoodClassifier {
  final ClassifierModel _model;

  FoodClassifier({required ClassifierModel model}) : _model = model;

  Future<List<ClassifierResult>> classify(
    ImageData imageData, {
    bool isTop3 = false,
  }) async {
    final adapter = ImageAdapter.fromImageData(imageData);
    final image = adapter.toImage();

    final input = _preprocess(image);
    final output = Uint8List(
      _model.outputTensor.shape.reduce((a, b) => a * b),
    );

    _model.interpreter.run(input, output);
    return _postprocess(output, isTop3: isTop3);
  }

  Uint8List _preprocess(img.Image image) {
    final height = _model.inputTensor.shape[1];
    final width = _model.inputTensor.shape[2];
    final resized = img.copyResize(image, width: width, height: height);

    return resized.getBytes(order: img.ChannelOrder.rgb);
  }

  List<ClassifierResult> _postprocess(Uint8List output, {bool isTop3 = false}) {
    final tensor = _model.outputTensor;
    final scale = tensor.params.scale;
    final zero = tensor.params.zeroPoint;

    final results = List<ClassifierResult>.generate(output.length, (i) {
      final score = (output[i] - zero) * scale;
      return ClassifierResult(_model.labels[i], score);
    });

    results.removeWhere((res) => res.score == zero);
    results.sort((a, b) => b.score.compareTo(a.score));

    if (isTop3) {
      return results.take(3).toList();
    }
    return results;
  }

  void dispose() {
    _model.dispose();
  }
}
