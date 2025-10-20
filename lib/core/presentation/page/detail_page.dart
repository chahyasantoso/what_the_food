import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/core/data/service/mealdb_api_service.dart';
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
    Future.microtask(
      () => provider.searchMeal(widget.classifierResult.label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600 ? true : false;

        return Padding(
          padding: const EdgeInsets.all(0.0),
          child: NestedScrollView(
            physics: const ClampingScrollPhysics(),
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  pinned: true,
                  automaticallyImplyLeading: false,
                  expandedHeight: 250,
                  flexibleSpace: FlexibleSpaceBar(
                    expandedTitleScale: 1,
                    title: ClassifierResultWidget(
                      result: widget.classifierResult,
                    ),
                    titlePadding: EdgeInsets.only(left: 16, bottom: 12),
                    background: Image.file(
                      File(widget.source.path),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SliverAppBar(
                  pinned: false,
                  automaticallyImplyLeading: false,
                  collapsedHeight: 100,
                  expandedHeight: 100,
                  flexibleSpace: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: NutritionDetail(
                      nutritions: [
                        NutritionModel('Cal', '150'),
                        NutritionModel('Protein', '150'),
                        NutritionModel('Fat', '150'),
                        NutritionModel('Fiber', '150'),
                        NutritionModel('Cal', '150'),
                      ],
                    ),
                  ),
                ),
                SliverAppBar(
                  pinned: true,
                  automaticallyImplyLeading: false,
                  collapsedHeight: kToolbarHeight,
                  expandedHeight: kToolbarHeight,
                  flexibleSpace: ListTile(
                    leading: Icon(Icons.restaurant),
                    title: Text('MealDB'),
                    trailing: Consumer<DetailProvider>(
                      builder: (context, provider, child) {
                        return switch (provider.detailState) {
                          DetailSuccess(:final meals) when meals.isNotEmpty =>
                            Badge(
                              label: Text('${meals.length}'),
                              backgroundColor: ColorScheme.of(context).primary,
                              child: const Icon(Icons.format_list_bulleted),
                            ),
                          _ => SizedBox(),
                        };
                      },
                    ),
                  ),
                ),
              ];
            },
            body: Consumer<DetailProvider>(
              builder: (context, provider, child) {
                return switch (provider.detailState) {
                  DetailLoading() => Center(
                    child: CircularProgressIndicator(),
                  ),
                  DetailSuccess(:final meals) =>
                    meals.isEmpty
                        ? Center(
                            child: Text('No meals found in MealsDB'),
                          )
                        : PageView.builder(
                            itemCount: meals.length,
                            itemBuilder: (context, index) {
                              return MealDetail(meal: meals[index]);
                            },
                          ),
                  DetailError(:final message) => Center(
                    child: Text(message),
                  ),
                  _ => SizedBox(),
                };
              },
            ),
          ),
        );
      },
    );
  }
}

class ClassifierResultWidget extends StatelessWidget {
  final ClassifierResult result;

  const ClassifierResultWidget({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final label = result.label;
    final percentScore = '${(result.score * 100).toStringAsFixed(2)}%';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text('$label - $percentScore'),
      ),
    );
  }
}

class NutritionDetail extends StatelessWidget {
  final List<NutritionModel> nutritions;
  const NutritionDetail({super.key, required this.nutritions});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: 8,
        children: [
          for (NutritionModel nutrition in nutritions)
            Expanded(
              child: NutritionCard(
                title: nutrition.name,
                value: nutrition.value,
              ),
            ),
        ],
      ),
    );
  }
}

class NutritionModel {
  final String name;
  final String value;
  NutritionModel(this.name, this.value);
}

class NutritionCard extends StatelessWidget {
  final String title;
  final String value;
  const NutritionCard({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorScheme.of(context).primaryContainer,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Column(
        children: [
          Text(
            title,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            value,
            overflow: TextOverflow.clip,
            maxLines: 3,
          ),
        ],
      ),
    );
  }
}

class MealDetail extends StatelessWidget {
  final Meal meal;
  const MealDetail({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ClipRRect(
        borderRadius: BorderRadiusGeometry.all(Radius.circular(20)),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            SizedBox(
              width: double.infinity,
              height: 216,
              child: CachedNetworkImage(
                imageUrl: meal.thumb,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) {
                  return Center(
                    child: Text("Image loading error"),
                  );
                },
              ),
            ),

            Align(
              alignment: Alignment.bottomCenter,
              child: Column(
                children: [
                  SizedBox(
                    height: 200,
                  ),
                  SectionExpansion(
                    leading: Icon(Icons.fastfood),
                    title: Text('Ingredients'),
                    childrenPadding: EdgeInsets.symmetric(horizontal: 16),
                    color: ColorScheme.of(context).secondaryContainer,
                    children: [
                      if (meal.ingredients.isEmpty)
                        Center(child: Text('No ingredients')),
                      for (final ingredient in meal.ingredients)
                        Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text(ingredient.name)),
                                Expanded(
                                  child: Text(
                                    ingredient.measure,
                                    textAlign: TextAlign.end,
                                  ),
                                ),
                              ],
                            ),
                            Divider(),
                          ],
                        ),
                    ],
                  ),
                  SectionExpansion(
                    leading: Icon(Icons.menu_book_outlined),
                    title: Text('Instructions'),
                    initiallyExpanded: true,
                    color: ColorScheme.of(context).tertiaryContainer,
                    backgroundColor: ColorScheme.of(context).secondaryContainer,
                    children: [
                      meal.instruction.isEmpty
                          ? ConstrainedBox(
                              constraints: BoxConstraints(minHeight: 200),
                              child: Center(
                                child: Text('No instruction'),
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(meal.instruction),
                            ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionExpansion extends StatelessWidget {
  final Widget? leading;
  final Widget title;
  final Color? color;
  final Color? backgroundColor;
  final bool initiallyExpanded;
  final List<Widget> children;
  final EdgeInsetsGeometry? childrenPadding;

  const SectionExpansion({
    super.key,
    this.leading,
    required this.title,
    this.color,
    this.backgroundColor,
    this.initiallyExpanded = false,
    this.children = const [],
    this.childrenPadding,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: ColorScheme.of(context).shadow.withAlpha(50),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ExpansionTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          collapsedBackgroundColor: color,
          backgroundColor: color,
          leading: leading,
          title: title,
          initiallyExpanded: initiallyExpanded,
          childrenPadding: childrenPadding,
          children: children,
        ),
      ),
    );
  }
}
