import 'package:flutter/material.dart';

enum FoodColor {
  orange("Orange", Color.fromARGB(255, 224, 83, 40)),
  green("Green", Color.fromARGB(255, 0, 104, 89)),
  yellow("Yellow", Color.fromARGB(255, 244, 151, 22));

  final String name;
  final Color color;
  const FoodColor(this.name, this.color);
}
