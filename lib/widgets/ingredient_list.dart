import 'package:flutter/material.dart';

import '../models/meal_detail.dart';

class IngredientList extends StatelessWidget {
  const IngredientList({super.key, required this.ingredients});

  final List<Ingredient> ingredients;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final ingredient in ingredients)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.check, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(ingredient.name)),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(ingredient.measure, textAlign: TextAlign.end),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
