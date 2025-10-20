import 'package:flutter/material.dart';
import 'package:what_the_food/style/colors/food_color.dart';
import 'package:what_the_food/style/typography/food_text_style.dart';

class FoodTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      colorSchemeSeed: FoodColor.green.color,
      brightness: Brightness.light,
      textTheme: _textTheme,
      useMaterial3: true,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      colorSchemeSeed: FoodColor.green.color,
      brightness: Brightness.dark,
      textTheme: _textTheme,
      useMaterial3: true,
    );
  }

  static TextTheme get _textTheme {
    return TextTheme(
      displayLarge: FoodTextStyle.displayLarge,
      displayMedium: FoodTextStyle.displayMedium,
      displaySmall: FoodTextStyle.displaySmall,
      headlineLarge: FoodTextStyle.headlineLarge,
      headlineMedium: FoodTextStyle.headlineMedium,
      headlineSmall: FoodTextStyle.headlineSmall,
      titleLarge: FoodTextStyle.titleLarge,
      titleMedium: FoodTextStyle.titleMedium,
      titleSmall: FoodTextStyle.titleSmall,
      bodyLarge: FoodTextStyle.bodyLarge,
      bodyMedium: FoodTextStyle.bodyMedium,
      bodySmall: FoodTextStyle.bodySmall,
      labelLarge: FoodTextStyle.labelLarge,
      labelMedium: FoodTextStyle.labelMedium,
      labelSmall: FoodTextStyle.labelSmall,
    );
  }
}
