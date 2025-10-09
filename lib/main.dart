import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/data/service/food_classifier_isolate.dart';
import 'package:what_the_food/core/data/service/food_classifier_model.dart';
import 'package:what_the_food/core/data/service/image_service.dart';
import 'package:what_the_food/core/data/service/isolate_service.dart';
import 'package:what_the_food/core/presentation/page/camera_page.dart';
import 'package:what_the_food/core/presentation/provider/food_classifier_provider.dart';
import 'package:what_the_food/core/presentation/provider/my_image_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final model = await FoodClassifierModel.fromAsset();

  runApp(
    MultiProvider(
      providers: [
        Provider(
          create: (_) => ImageService(),
        ),
        Provider.value(
          value: model,
        ),
        Provider(
          create: (context) => IsolateService(),
        ),
        Provider(
          create: (context) => FoodClassifierIsolate(
            model: context.read<FoodClassifierModel>(),
            isolateService: context.read<IsolateService>(),
          )..init(),
        ),
        ChangeNotifierProvider(
          create: (context) => FoodClassifierProvider(
            context.read<FoodClassifierIsolate>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => MyImageProvider(
            context.read<ImageService>(),
          ),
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
