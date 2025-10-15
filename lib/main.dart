import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/data/service/camera_service.dart';
import 'package:what_the_food/core/data/service/food_classifier_isolate.dart';
import 'package:what_the_food/core/data/service/food_classifier_model.dart';
import 'package:what_the_food/core/data/service/image_picker_service.dart';
import 'package:what_the_food/core/data/service/isolate_service.dart';
import 'package:what_the_food/core/presentation/page/classifier_page.dart';
import 'package:what_the_food/core/presentation/provider/camera_provider.dart';
import 'package:what_the_food/core/presentation/provider/food_classifier_provider.dart';
import 'package:what_the_food/core/presentation/provider/image_picker_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final model = await FoodClassifierModel.fromAsset();

  runApp(
    MultiProvider(
      providers: [
        Provider(
          create: (_) => ImagePickerService(),
        ),
        Provider<FoodClassifierModel>.value(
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
          create: (context) => ImagePickerProvider(
            context.read<ImagePickerService>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => CameraProvider(CameraService())..init(),
          lazy: false,
        ),
        ChangeNotifierProvider(
          create: (context) => ClassifierProvider(
            context.read<FoodClassifierIsolate>(),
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.light,

      home: ClassifierPage(),
    );
  }
}
