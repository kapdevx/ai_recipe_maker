import '../entities/ingredient.dart';
import '../repositories/recipe_repository.dart';

class GetSuggestedIngredients {
  final RecipeRepository repository;

  const GetSuggestedIngredients(this.repository);

  Future<List<Ingredient>> call() async {
    return repository.getSuggestedIngredients();
  }
}
