import 'package:flutter/material.dart';
import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/style/typography/food_text_style.dart';

class ClassifierResultWidget extends StatelessWidget {
  final List<ClassifierResult> result;
  final AlignmentGeometry alignment;
  final Color? backgroundColor;

  const ClassifierResultWidget({
    super.key,
    required this.result,
    this.alignment = AlignmentGeometry.center,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return CardTheme(
      data: Theme.of(context).cardTheme.copyWith(
        shape: const StadiumBorder(),
        color: backgroundColor ?? ColorScheme.of(context).tertiaryContainer,
      ),
      child: Align(
        alignment: alignment,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: result.length,
          itemBuilder: (context, index) {
            final label = result[index].label;
            final percentScore =
                '${(result[index].score * 100).toStringAsFixed(2)}%';

            return Align(
              alignment: alignment,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 200),
                    child: Card.filled(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 16,
                        ),
                        child: Text(
                          label,
                          style: FoodTextStyle.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          softWrap: false,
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
          },
        ),
      ),
    );
  }
}
