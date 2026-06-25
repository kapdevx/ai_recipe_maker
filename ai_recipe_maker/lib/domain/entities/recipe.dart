class Recipe {
  final String id;
  final String name;
  final String imageUrl;
  final int preparationTimeMinutes;
  final int servings;
  final String difficulty;
  final List<String> ingredients;
  final List<RecipeStep> steps;
  final List<String> categories;
  final bool isFavorite;
  final DateTime? createdAt;

  const Recipe({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.preparationTimeMinutes,
    required this.servings,
    required this.difficulty,
    required this.ingredients,
    required this.steps,
    required this.categories,
    this.isFavorite = false,
    this.createdAt,
  });

  Recipe copyWith({
    String? id,
    String? name,
    String? imageUrl,
    int? preparationTimeMinutes,
    int? servings,
    String? difficulty,
    List<String>? ingredients,
    List<RecipeStep>? steps,
    List<String>? categories,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      preparationTimeMinutes:
          preparationTimeMinutes ?? this.preparationTimeMinutes,
      servings: servings ?? this.servings,
      difficulty: difficulty ?? this.difficulty,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      categories: categories ?? this.categories,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Recipe && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class RecipeStep {
  final int stepNumber;
  final String description;

  const RecipeStep({
    required this.stepNumber,
    required this.description,
  });
}
