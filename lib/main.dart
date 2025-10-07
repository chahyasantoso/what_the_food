import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/data/service/classifier_service.dart';
import 'package:what_the_food/core/data/service/food_classifier.dart';
import 'package:what_the_food/core/data/service/food_classifier_isolate.dart';
import 'package:what_the_food/core/data/service/image_service.dart';
import 'package:what_the_food/core/presentation/page/camera_page.dart';
import 'package:what_the_food/core/presentation/provider/my_image_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final ClassifierService classifier = await ClassifierService.fromAsset(
    modelPath: FoodClassifier.modelPath,
    labelsPath: FoodClassifier.labelsPath,
  );

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => ImageService()),
        Provider.value(
          value: classifier,
        ),
        Provider(
          create: (context) =>
              FoodClassifierIsolate(service: context.read<ClassifierService>())
                ..init(),
        ),
        ChangeNotifierProvider(
          create: (context) => MyImageProvider(context.read<ImageService>()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: CameraPage(),
    );
  }
}
