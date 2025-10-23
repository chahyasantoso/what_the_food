import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/core/presentation/page/classifier_result_widget.dart';
import 'package:what_the_food/core/presentation/page/meal_widget.dart';
import 'package:what_the_food/core/presentation/page/nutrition_info_widget.dart';
import 'package:what_the_food/core/presentation/provider/detail_provider.dart';

class DetailPage extends StatefulWidget {
  final XFile source;
  final ClassifierResult classifierResult;

  const DetailPage({
    super.key,
    required this.source,
    required this.classifierResult,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  @override
  void initState() {
    super.initState();
    final provider = context.read<DetailProvider>()..resetState();
    Future.microtask(() {
      provider.fetchNutrition(widget.classifierResult.label);
      provider.searchMeal(widget.classifierResult.label);
    });
  }

  @override
  Widget build(BuildContext context) {
    final nutritionWidget = _buildNutritionInfo();

    return NestedScrollView(
      physics: ClampingScrollPhysics(),
      headerSliverBuilder: (context, innerBoxIsScrolled) {
        return [
          SliverAppBar(
            pinned: true,
            expandedHeight: 250,
            flexibleSpace: FlexibleSpaceBar(
              expandedTitleScale: 1,
              title: ClassifierResultWidget(
                alignment: Alignment.bottomRight,
                result: [widget.classifierResult],
              ),
              titlePadding: EdgeInsets.all(4),
              background: Image.file(
                File(widget.source.path),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: nutritionWidget,
          ),
        ];
      },
      body: Selector<DetailProvider, MealState>(
        selector: (context, provider) => provider.mealState,
        builder: (context, mealState, child) {
          return switch (mealState) {
            MealLoading() => Center(
              child: CircularProgressIndicator(),
            ),
            MealSuccess(:final meals) =>
              meals.isEmpty
                  ? Center(
                      child: Text('No meals found in MealsDB'),
                    )
                  : PageView.builder(
                      itemCount: meals.length,
                      itemBuilder: (context, index) {
                        return MealWidget(meal: meals[index]);
                      },
                    ),
            MealError(:final message) => Center(
              child: Text(message),
            ),
            _ => SizedBox(),
          };
        },
      ),
    );
  }

  Widget _buildNutritionInfo() {
    final nutritionState = context.select<DetailProvider, NutritionState>(
      (provider) => provider.nutritionState,
    );

    return SectionExpansion(
      leading: Icon(Icons.scale_outlined),
      title: Text('Nutrition Info'),
      subTitle: switch (nutritionState) {
        NutritionSuccess(:final info) when info != null => Text(
          'Serving size ${info.servingSize}',
        ),
        _ => SizedBox(),
      },
      initiallyExpanded: true,
      childrenPadding: EdgeInsets.only(
        top: 8,
        left: 16,
        bottom: 16,
        right: 16,
      ),
      children: [
        switch (nutritionState) {
          NutritionLoading() => Center(
            child: CircularProgressIndicator(),
          ),
          NutritionError(:final message) => Center(
            child: Text(message),
          ),
          NutritionSuccess(:final info) =>
            info != null
                ? NutritionInfoWidget(info: info)
                : Center(
                    child: Text('Nutrition info not found'),
                  ),
          _ => SizedBox(),
        },
      ],
    );
  }
}
