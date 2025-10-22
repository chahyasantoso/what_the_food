import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:what_the_food/core/data/service/classifier_model.dart';
import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/core/data/service/image_adapter.dart';

class ClassifierConfig {
  final double threshold;
  final int topN;

  ClassifierConfig({
    this.threshold = 0.5,
    this.topN = 1,
  });
}

class FoodClassifier {
  final ClassifierModel _model;
  FoodClassifier({required ClassifierModel model}) : _model = model;

  ClassifierConfig config = ClassifierConfig();

  Future<List<ClassifierResult>> classify(ImageData imageData) async {
    final adapter = ImageAdapter(imageData: imageData);
    final image = adapter.toImage();

    final input = _preprocess(image);
    final output = Uint8List(
      _model.outputTensor.shape.reduce((a, b) => a * b),
    );
    _model.interpreter.run(input, output);

    return _postprocess(output);
  }

  Uint8List _preprocess(img.Image image) {
    final height = _model.inputTensor.shape[1];
    final width = _model.inputTensor.shape[2];
    final resized = img.copyResize(image, width: width, height: height);

    return resized.getBytes(order: img.ChannelOrder.rgb);
  }

  List<ClassifierResult> _postprocess(Uint8List output) {
    final tensor = _model.outputTensor;
    final scale = tensor.params.scale;
    final zero = tensor.params.zeroPoint;

    final results = List<ClassifierResult>.generate(output.length, (i) {
      final score = (output[i] - zero) * scale;
      return ClassifierResult(_model.labels[i], score);
    });

    results.removeWhere((res) => res.score < config.threshold);
    results.sort((a, b) => b.score.compareTo(a.score));

    return config.topN > 0 ? results.take(config.topN).toList() : results;
  }

  void dispose() {
    _model.dispose();
  }
}
