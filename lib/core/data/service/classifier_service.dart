import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:what_the_food/core/data/service/classifier_data.dart';

class ClassifierService {
  ClassifierService({required this.interpreter, required this.labels}) {
    _inputTensor = interpreter.getInputTensors().first;
    _outputTensor = interpreter.getOutputTensors().first;
  }

  final Interpreter interpreter;
  final List<String> labels;

  late final Tensor _inputTensor;
  late final Tensor _outputTensor;
  Tensor get inputTensor => _inputTensor;
  Tensor get outputTensor => _outputTensor;

  factory ClassifierService.fromData(ClassifierData data) {
    return ClassifierService(
      interpreter: Interpreter.fromAddress(data.interpreterAddress),
      labels: data.labels,
    );
  }

  ClassifierData toData() => ClassifierData(
    interpreterAddress: interpreter.address,
    labels: labels,
  );

  static Future<ClassifierService> fromAsset({
    required String modelPath,
    required String labelsPath,
  }) async {
    final options = InterpreterOptions()
      ..useNnApiForAndroid = true
      ..useMetalDelegateForIOS = true;

    final interpreter = await Interpreter.fromAsset(
      modelPath,
      options: options,
    );

    final labelTxt = await rootBundle.loadString(labelsPath);
    final labels = labelTxt.split('\n');

    return ClassifierService(
      interpreter: interpreter,
      labels: labels,
    );
  }

  void dispose() => interpreter.close();
}
