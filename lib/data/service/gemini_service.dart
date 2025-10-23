import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:what_the_food/env/env.dart';

class GeminiService {
  late final GenerativeModel model;

  GeminiService() {
    final apiKey = Env.geminiApiKey;
    model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: apiKey,
      systemInstruction: Content.system('Explain briefly'),
    );
  }

  final nutritionConfig = GenerationConfig(
    temperature: 0,
    responseMimeType: 'application/json',
    responseSchema: Schema(
      SchemaType.object,
      requiredProperties: ['nutrition_info'],
      properties: {
        'nutrition_info': Schema(
          SchemaType.object,
          requiredProperties: [
            'food_item',
            'serving_size',
            'nutritions',
          ],
          properties: {
            'food_item': Schema(SchemaType.string),
            'serving_size': Schema(SchemaType.string),
            'nutritions': Schema(
              SchemaType.array,
              items: Schema(
                SchemaType.object,
                requiredProperties: [
                  'nutrient',
                  'value',
                  'unit',
                ],
                properties: {
                  'nutrient': Schema(SchemaType.string),
                  'value': Schema(SchemaType.integer),
                  'unit': Schema(SchemaType.string),
                },
              ),
            ),
          },
        ),
      },
    ),
  );

  Future<GenerateNutritionResponse> generateNutritionContent({
    required String foodItem,
    List<String> nutritions = const [
      'Calories',
      'Protein',
      'Carbohydrates',
      'Fat',
      'Fiber',
    ],
  }) async {
    final prompt =
        '''Provide brief nutritional information for $foodItem.
        If the food is not identified, set nutrition_info to null.
        The nutritional information displayed should only include: ${nutritions.toString()}
        ''';

    final content = [Content.text(prompt)];
    final response = await model.generateContent(
      content,
      generationConfig: nutritionConfig,
    );

    try {
      return GenerateNutritionResponse.fromJson(
        jsonDecode(response.text ?? ''),
      );
    } catch (e) {
      throw StateError('json decode error ${e.toString()}');
    }
  }
}

class GenerateNutritionResponse {
  final NutritionInfo? nutritionInfo;
  GenerateNutritionResponse({this.nutritionInfo});

  factory GenerateNutritionResponse.fromJson(Map<String, dynamic> json) {
    final nutritionInfo = json['nutrition_info'];
    if (nutritionInfo == null) return GenerateNutritionResponse();

    return GenerateNutritionResponse(
      nutritionInfo: NutritionInfo.fromJson(nutritionInfo),
    );
  }
}

class NutritionInfo {
  final String foodItem;
  final String servingSize;
  final List<Nutrition> nutritions;

  NutritionInfo({
    required this.foodItem,
    required this.servingSize,
    required this.nutritions,
  });

  factory NutritionInfo.fromJson(Map<String, dynamic> json) {
    return NutritionInfo(
      foodItem: json['food_item'],
      servingSize: json['serving_size'],
      nutritions: List<Nutrition>.from(
        json['nutritions'].map((info) => Nutrition.fromJson(info)),
      ),
    );
  }
}

class Nutrition {
  final String nutrient;
  final int value;
  final String unit;

  const Nutrition(
    this.nutrient,
    this.value,
    this.unit,
  );

  factory Nutrition.fromJson(Map<String, dynamic> json) {
    return Nutrition(
      json['nutrient'],
      json['value'],
      json['unit'],
    );
  }
}
