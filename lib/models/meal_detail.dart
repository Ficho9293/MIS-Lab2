class Ingredient {
  final String name;
  final String measure;

  const Ingredient({required this.name, required this.measure});
}

/// Целосен рецепт.
class MealDetail {
  final String id;
  final String name;
  final String imageUrl;
  final String instructions;
  final List<Ingredient> ingredients;
  final String? youtubeUrl;

  const MealDetail({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.instructions,
    required this.ingredients,
    this.youtubeUrl,
  });

  factory MealDetail.fromJson(Map<String, dynamic> json) {
    // API-то враќа strIngredient1..20 и strMeasure1..20, наместо листа.
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final name = (json['strIngredient$i'] as String? ?? '').trim();
      final measure = (json['strMeasure$i'] as String? ?? '').trim();
      if (name.isNotEmpty) {
        ingredients.add(Ingredient(name: name, measure: measure));
      }
    }

    final youtube = (json['strYoutube'] as String? ?? '').trim();

    return MealDetail(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      imageUrl: json['strMealThumb'] ?? '',
      instructions: json['strInstructions'] ?? '',
      ingredients: ingredients,
      youtubeUrl: youtube.isEmpty ? null : youtube,
    );
  }
}
