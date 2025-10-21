import 'package:flutter/material.dart';
import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/style/typography/food_text_style.dart';

class ClassifierResultWidget extends StatelessWidget {
  final ClassifierResult result;
  final MainAxisAlignment mainAxisAlignment;
  final Color? backgroundColor;

  const ClassifierResultWidget({
    super.key,
    required this.result,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final label = result.label;
    final percentScore = '${(result.score * 100).toStringAsFixed(2)}%';

    return CardTheme(
      data: Theme.of(context).cardTheme.copyWith(
        shape: const StadiumBorder(),
        color: backgroundColor ?? ColorScheme.of(context).tertiaryContainer,
      ),
      child: Row(
        mainAxisAlignment: mainAxisAlignment,
        children: [
          Flexible(
            child: Card.filled(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 4,
                  horizontal: 16,
                ),
                child: Text(
                  label,
                  style: FoodTextStyle.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          Card.filled(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 4,
                horizontal: 16,
              ),
              child: Text(
                percentScore,
                style: FoodTextStyle.titleMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
