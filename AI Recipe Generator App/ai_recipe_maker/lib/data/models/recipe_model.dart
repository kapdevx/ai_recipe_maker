import '../../domain/entities/recipe.dart';

class RecipeStepModel extends RecipeStep {
  const RecipeStepModel({
    required super.stepNumber,
    required super.description,
  });

  factory RecipeStepModel.fromJson(Map<String, dynamic> json) {
    return RecipeStepModel(
      stepNumber: json['stepNumber'] as int,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stepNumber': stepNumber,
      'description': description,
    };
  }
}

class RecipeModel extends Recipe {
  const RecipeModel({
    required super.id,
    required super.name,
    required super.imageUrl,
    required super.preparationTimeMinutes,
    required super.servings,
    required super.difficulty,
    required super.ingredients,
    required super.steps,
    required super.categories,
    super.isFavorite,
    super.createdAt,
  });

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['id'] as String,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String,
      preparationTimeMinutes: json['preparationTimeMinutes'] as int,
      servings: json['servings'] as int,
      difficulty: json['difficulty'] as String,
      ingredients: List<String>.from(json['ingredients'] as List),
      steps: (json['steps'] as List)
          .map((s) => RecipeStepModel.fromJson(s as Map<String, dynamic>))
          .toList(),
      categories: List<String>.from(json['categories'] as List),
      isFavorite: json['isFavorite'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
      'preparationTimeMinutes': preparationTimeMinutes,
      'servings': servings,
      'difficulty': difficulty,
      'ingredients': ingredients,
      'steps': steps
          .map((s) => {
                'stepNumber': s.stepNumber,
                'description': s.description,
              })
          .toList(),
      'categories': categories,
      'isFavorite': isFavorite,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory RecipeModel.fromEntity(Recipe recipe) {
    return RecipeModel(
      id: recipe.id,
      name: recipe.name,
      imageUrl: recipe.imageUrl,
      preparationTimeMinutes: recipe.preparationTimeMinutes,
      servings: recipe.servings,
      difficulty: recipe.difficulty,
      ingredients: recipe.ingredients,
      steps: recipe.steps,
      categories: recipe.categories,
      isFavorite: recipe.isFavorite,
      createdAt: recipe.createdAt,
    );
  }
}
