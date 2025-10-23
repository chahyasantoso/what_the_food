import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:what_the_food/style/typography/food_text_style.dart';

class SplashPage extends StatelessWidget {
  final String message;
  final VoidCallback? onError;
  const SplashPage({super.key, required this.message, this.onError});

  bool get _isError => onError != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: Lottie.asset(
              'assets/gradient_6.json',
              fit: BoxFit.fill,
              repeat: true,
            ),
          ),
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 80.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Lottie.asset(
                    'assets/food_carousel.json',
                    fit: BoxFit.fill,
                    width: 200,
                    height: 200,
                    repeat: true,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'What The Food',
                    style: FoodTextStyle.displaySmall,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    'From picture to plate — powered by AI',
                    style: FoodTextStyle.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 32),
                  Card.outlined(
                    color: _isError
                        ? ColorScheme.of(context).errorContainer
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 16,
                      ),
                      child: Text(
                        message,
                        style: FoodTextStyle.titleMedium.copyWith(
                          color: ColorScheme.of(context).primary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  _isError
                      ? FilledButton(
                          onPressed: onError,
                          child: Text('Retry'),
                        )
                      : SizedBox(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
