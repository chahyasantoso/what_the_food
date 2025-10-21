import 'package:flutter/material.dart';
import 'package:what_the_food/core/data/service/gemini_service.dart';
import 'package:what_the_food/style/typography/food_text_style.dart';

class NutritionInfoWidget extends StatelessWidget {
  final NutritionInfo info;
  const NutritionInfoWidget({super.key, required this.info});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: 8,
      children: [
        for (Nutrition nutrition in info.nutritions)
          Expanded(
            child: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: ColorScheme.of(context).inversePrimary,
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              child: Column(
                children: [
                  Text(
                    nutrition.nutrient,
                    style: FoodTextStyle.labelMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    nutrition.value.toString(),
                    overflow: TextOverflow.clip,
                  ),
                  Text(
                    nutrition.unit,
                    overflow: TextOverflow.clip,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
