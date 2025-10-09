import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:what_the_food/core/data/service/model_metadata.dart';

class FoodClassifierModel {
  final Interpreter interpreter;
  final List<String> labels;

  late final Tensor _inputTensor;
  late final Tensor _outputTensor;
  Tensor get inputTensor => _inputTensor;
  Tensor get outputTensor => _outputTensor;

  FoodClassifierModel({required this.interpreter, required this.labels}) {
    _inputTensor = interpreter.getInputTensors().first;
    _outputTensor = interpreter.getOutputTensors().first;
  }

  factory FoodClassifierModel.fromMetadata(ModelInfo modelInfo) {
    return FoodClassifierModel(
      interpreter: Interpreter.fromAddress(modelInfo.interpreterAddress),
      labels: modelInfo.labels,
    );
  }

  ModelInfo toModelInfo() => ModelInfo(
    interpreterAddress: interpreter.address,
    labels: labels,
  );

  static Future<FoodClassifierModel> fromAsset() async {
    final String modelPath = 'assets/mobilenet.tflite';
    final String labelsPath = 'assets/labels.txt';

    final options = InterpreterOptions()
      ..useNnApiForAndroid = true
      ..useMetalDelegateForIOS = true;

    final interpreter = await Interpreter.fromAsset(
      modelPath,
      options: options,
    );

    final labelTxt = await rootBundle.loadString(labelsPath);
    final labels = labelTxt.split('\n');

    return FoodClassifierModel(
      interpreter: interpreter,
      labels: labels,
    );
  }

  void dispose() => interpreter.close();
}
