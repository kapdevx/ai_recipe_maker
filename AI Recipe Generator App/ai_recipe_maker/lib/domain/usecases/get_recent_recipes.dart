import '../entities/recipe.dart';
import '../repositories/recipe_repository.dart';

class GetRecentRecipes {
  final RecipeRepository repository;

  const GetRecentRecipes(this.repository);

  Future<List<Recipe>> call() async {
    return repository.getRecentRecipes();
  }
}
