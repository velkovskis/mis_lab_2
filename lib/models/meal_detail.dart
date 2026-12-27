class MealDetail {
  final String name;
  final String image;
  final String instructions;
  final String youtubeUrl;
  final List<String> ingredients;

  MealDetail({
    required this.name,
    required this.image,
    required this.instructions,
    required this.youtubeUrl,
    required this.ingredients,
  });

  factory MealDetail.fromJson(Map<String, dynamic> json) {
    // The API returns strIngredient1..20 and strMeasure1..20,
    // and the unused ones are empty or null.
    final ingredients = <String>[];
    for (int i = 1; i <= 20; i++) {
      final String ingredient = (json['strIngredient$i'] ?? '').trim();
      final String measure = (json['strMeasure$i'] ?? '').trim();
      if (ingredient.isNotEmpty) {
        ingredients.add('$measure $ingredient'.trim());
      }
    }

    return MealDetail(
      name: json['strMeal'],
      image: json['strMealThumb'] ?? '',
      instructions: json['strInstructions'] ?? '',
      youtubeUrl: json['strYoutube'] ?? '',
      ingredients: ingredients,
    );
  }
}
