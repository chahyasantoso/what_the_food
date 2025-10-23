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
import 'package:what_the_food/core/presentation/page/splash_page.dart';
import 'package:what_the_food/core/presentation/provider/camera_classifier_provider.dart';
import 'package:what_the_food/core/presentation/provider/detail_provider.dart';
import 'package:what_the_food/core/presentation/provider/gallery_classifier_provider.dart';
import 'package:what_the_food/core/presentation/provider/home_page_provider.dart';
import 'package:what_the_food/core/presentation/provider/model_loader_provider.dart';
import 'package:what_the_food/firebase_options.dart';
import 'package:what_the_food/style/theme/food_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<ImagePickerService>(create: (_) => ImagePickerService()),
        Provider<CameraService>(create: (_) => CameraService()),
        Provider<IsolateService>(create: (_) => IsolateService()),
        Provider<ApiServiceHttp>(create: (_) => ApiServiceHttp()),
        Provider<GeminiService>(create: (_) => GeminiService()),

        ChangeNotifierProvider(create: (_) => HomePageProvider()),
        ChangeNotifierProvider(
          create: (context) => DetailProvider(
            context.read<ApiServiceHttp>(),
            context.read<GeminiService>(),
          ),
        ),

        ChangeNotifierProvider(
          create: (context) => ModelLoaderProvider(
            modelName: 'vision-classifier-food-v1',
            modelPath: 'assets/mobilenet.tflite',
            labelPath: 'assets/labels.txt',
            isolateService: context.read<IsolateService>(),
          )..load(),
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
      home: _buildHomePage(context),
    );
  }

  Widget _buildHomePage(BuildContext context) {
    return Consumer<ModelLoaderProvider>(
      builder: (context, provider, child) {
        return AnimatedSwitcher(
          duration: Duration(milliseconds: 500),
          child: switch (provider.loaderState) {
            LoaderLoading(:final message) => SplashPage(
              message: message,
            ),
            LoaderError(:final message) => SplashPage(
              message: message,
              onError: provider.load,
            ),
            LoaderReady(:final model, :final classifier) => MultiProvider(
              providers: [
                Provider<ClassifierModel>.value(value: model),
                Provider<FoodClassifierIsolate>.value(value: classifier),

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
                  ),
                ),
              ],
              child: HomePage(),
            ),
          },
        );
      },
    );
  }
}
