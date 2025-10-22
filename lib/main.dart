import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/data/service/api_service_http.dart';
import 'package:what_the_food/core/data/service/camera_service.dart';
import 'package:what_the_food/core/data/service/classifier_model.dart';
import 'package:what_the_food/core/data/service/food_classifier_isolate.dart';
import 'package:what_the_food/core/data/service/gemini_service.dart';
import 'package:what_the_food/core/data/service/image_picker_service.dart';
import 'package:what_the_food/core/data/service/isolate_service.dart';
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

  final modelName = 'vision-classifier-food-v1';
  final modelPath = 'assets/mobilenet.tflite';
  final labelPath = 'assets/labels.txt';

  late final ClassifierModel classifierModel;
  try {
    classifierModel = await ClassifierModel.fromFirebase(
      modelName: modelName,
      labelPath: labelPath,
    ).timeout(const Duration(seconds: 10));
  } catch (e) {
    debugPrint('Error loading firebase');
    classifierModel = await ClassifierModel.fromAsset(
      modelPath: modelPath,
      labelPath: labelPath,
    );
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<ImagePickerService>(create: (_) => ImagePickerService()),
        Provider<CameraService>(create: (_) => CameraService()),
        Provider<IsolateService>(create: (_) => IsolateService()),
        Provider<ApiServiceHttp>(create: (_) => ApiServiceHttp()),
        Provider<GeminiService>(create: (_) => GeminiService()),
        Provider<ClassifierModel>.value(value: classifierModel),
        Provider<FoodClassifierIsolate>(
          create: (context) => FoodClassifierIsolate(
            model: context.read<ClassifierModel>(),
            isolateService: context.read<IsolateService>(),
          )..init(),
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

        ChangeNotifierProvider(create: (_) => HomePageProvider()),
        ChangeNotifierProvider(
          create: (context) => DetailProvider(
            context.read<ApiServiceHttp>(),
            context.read<GeminiService>(),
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
      title: 'What The Food',
      theme: FoodTheme.lightTheme,
      darkTheme: FoodTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: HomePage(),
    );
  }
}
