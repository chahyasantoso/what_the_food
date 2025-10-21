import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/core/presentation/page/classifier_result_widget.dart';
import 'package:what_the_food/core/presentation/page/meal_widget.dart';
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
    final provider = context.read<DetailProvider>();
    Future.microtask(() {
      provider.searchMeal(widget.classifierResult.label);
    });
  }

  @override
  Widget build(BuildContext context) {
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
                result: widget.classifierResult,
                mainAxisAlignment: MainAxisAlignment.end,
              ),
              titlePadding: EdgeInsets.all(4),
              background: Image.file(
                File(widget.source.path),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ];
      },
      body: Consumer<DetailProvider>(
        builder: (context, provider, child) {
          return switch (provider.detailState) {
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
}
