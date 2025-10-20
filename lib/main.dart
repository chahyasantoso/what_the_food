import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/data/service/camera_service.dart';
import 'package:what_the_food/core/data/service/classifier_model.dart';
import 'package:what_the_food/core/data/service/food_classifier_isolate.dart';
import 'package:what_the_food/core/data/service/image_picker_service.dart';
import 'package:what_the_food/core/data/service/isolate_service.dart';
import 'package:what_the_food/core/data/service/mealdb_api_service.dart';
import 'package:what_the_food/core/presentation/page/home_page.dart';
import 'package:what_the_food/core/presentation/provider/camera_classifier_provider.dart';
import 'package:what_the_food/core/presentation/provider/detail_provider.dart';
import 'package:what_the_food/core/presentation/provider/gallery_classifier_provider.dart';
import 'package:what_the_food/core/presentation/provider/home_page_provider.dart';
import 'package:what_the_food/firebase_options.dart';
import 'package:what_the_food/style/theme/food_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final String modelPath = 'assets/mobilenet.tflite';
  final String modelName = 'vision-classifier-food-v1';
  final String labelsPath = 'assets/labels.txt';

  final foodModel = await ClassifierModel.fromAsset(
    modelPath: modelPath,
    labelPath: labelsPath,
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<IsolateService>(
          create: (context) => IsolateService(),
        ),
        Provider<FoodClassifierIsolate>(
          create: (context) => FoodClassifierIsolate(
            model: foodModel,
            isolateService: context.read<IsolateService>(),
          )..init(),
        ),

        Provider<ImagePickerService>(
          create: (_) => ImagePickerService(),
        ),
        Provider<CameraService>(
          create: (_) => CameraService(),
        ),

        ChangeNotifierProvider(
          create: (context) => GalleryClassifierProvider(
            context.read<ImagePickerService>(),
            context.read<FoodClassifierIsolate>(),
          ),
        ),

        ChangeNotifierProvider(
          create: (context) => CameraClassifierProvider(
            context.read<CameraService>(),
            context.read<FoodClassifierIsolate>(),
          )..init(),
          lazy: false,
        ),

        ChangeNotifierProvider(
          create: (context) => HomePageProvider(),
        ),

        ChangeNotifierProvider(
          create: (context) => DetailProvider(ApiServiceHttp()),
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
      theme: FoodTheme.lightTheme,
      darkTheme: FoodTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: HomePage(),
    );
  }
}
