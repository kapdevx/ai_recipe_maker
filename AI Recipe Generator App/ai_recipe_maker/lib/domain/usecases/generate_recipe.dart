import '../entities/recipe.dart';
import '../repositories/recipe_repository.dart';

class GenerateRecipe {
  final RecipeRepository repository;

  const GenerateRecipe(this.repository);

  Future<Recipe> call(List<String> ingredients) async {
    if (ingredients.isEmpty) {
      throw ArgumentError('At least one ingredient is required');
    }
    return repository.generateRecipe(ingredients);
  }
}
