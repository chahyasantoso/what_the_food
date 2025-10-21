import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:what_the_food/core/data/service/api_service_http.dart';
import 'package:what_the_food/core/presentation/page/nutrition_info_widget.dart';
import 'package:what_the_food/core/presentation/provider/detail_provider.dart';
import 'package:what_the_food/style/typography/food_text_style.dart';

class MealWidget extends StatefulWidget {
  final Meal meal;
  const MealWidget({super.key, required this.meal});

  @override
  State<MealWidget> createState() => _MealWidgetState();
}

class _MealWidgetState extends State<MealWidget> {
  @override
  void initState() {
    super.initState();
    final provider = context.read<DetailProvider>();
    Future.microtask(() {
      provider.fetchNutrition(widget.meal.name);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Column(
          children: [
            _buildHeader(),
            SizedBox(height: 16),
            _buildNutritionInfo(),
            _buildIngredients(),
            _buildInstructions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 16,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: CachedNetworkImage(
              imageUrl: widget.meal.thumb,
              width: 125,
              height: 125,
              errorWidget: (context, url, error) {
                return Center(
                  child: Icon(Icons.broken_image_outlined),
                );
              },
            ),
          ),
          Flexible(
            child: Text(
              widget.meal.name,
              style: FoodTextStyle.titleLarge,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredients() {
    return SectionExpansion(
      leading: Icon(Icons.fastfood),
      title: Text('Ingredients'),
      childrenPadding: EdgeInsets.symmetric(horizontal: 16),
      color: ColorScheme.of(context).secondaryContainer,
      children: [
        if (widget.meal.ingredients.isEmpty)
          Center(child: Text('No ingredients')),
        for (final ingredient in widget.meal.ingredients)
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
    );
  }

  Widget _buildInstructions() {
    return SectionExpansion(
      leading: Icon(Icons.menu_book_outlined),
      title: Text('Instructions'),
      initiallyExpanded: true,
      color: ColorScheme.of(context).tertiaryContainer,
      backgroundColor: ColorScheme.of(context).secondaryContainer,
      children: [
        widget.meal.instruction.isEmpty
            ? ConstrainedBox(
                constraints: BoxConstraints(minHeight: 200),
                child: Center(
                  child: Text('No instruction'),
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(widget.meal.instruction),
              ),
      ],
    );
  }

  Widget _buildNutritionInfo() {
    return SectionExpansion(
      leading: Icon(Icons.scale_outlined),
      title: Text('Nutrition Info'),
      subTitle: Consumer<DetailProvider>(
        builder: (context, provider, child) {
          return switch (provider.nutritionState) {
            NutritionSuccess(:final info) when info != null => Text(
              'Serving size ${info.servingSize}',
            ),
            _ => SizedBox(),
          };
        },
      ),
      initiallyExpanded: true,
      childrenPadding: EdgeInsets.only(
        top: 8,
        left: 16,
        bottom: 16,
        right: 16,
      ),
      children: [
        Consumer<DetailProvider>(
          builder: (context, provider, child) {
            return switch (provider.nutritionState) {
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
            };
          },
        ),
      ],
    );
  }
}

class SectionExpansion extends StatelessWidget {
  final Widget? leading;
  final Widget title;
  final Widget? subTitle;
  final Color? color;
  final Color? backgroundColor;
  final bool initiallyExpanded;
  final List<Widget> children;
  final EdgeInsetsGeometry? childrenPadding;

  const SectionExpansion({
    super.key,
    this.leading,
    required this.title,
    this.subTitle,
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
      child: ExpansionTileTheme(
        data: Theme.of(context).expansionTileTheme.copyWith(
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
        ),
        child: ExpansionTile(
          leading: leading,
          title: DefaultTextStyle(
            style: FoodTextStyle.titleMedium.copyWith(
              color: ColorScheme.of(context).primary,
            ),
            child: title,
          ),
          subtitle: subTitle,
          initiallyExpanded: initiallyExpanded,
          childrenPadding: childrenPadding,
          children: children,
        ),
      ),
    );
  }
}
