import '../../domain/entities/recipe.dart';
import '../../domain/entities/ingredient.dart';
import '../../domain/repositories/recipe_repository.dart';
import '../datasources/recipe_remote_datasource.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  final RecipeRemoteDatasource remoteDatasource;

  // In-memory favorites store (would be local DB in production)
  final Set<String> _favoriteIds = {};

  RecipeRepositoryImpl({required this.remoteDatasource});

  @override
  Future<Recipe> generateRecipe(List<String> ingredients) async {
    final model = await remoteDatasource.generateRecipe(ingredients);
    return model;
  }

  @override
  Future<List<Recipe>> getRecentRecipes() async {
    final models = await remoteDatasource.getRecentRecipes();
    return models.map((m) {
      if (_favoriteIds.contains(m.id)) {
        return m.copyWith(isFavorite: true);
      }
      return m;
    }).toList();
  }

  @override
  Future<Recipe?> getRecipeById(String id) async {
    final model = await remoteDatasource.getRecipeById(id);
    if (model == null) return null;
    if (_favoriteIds.contains(model.id)) {
      return model.copyWith(isFavorite: true);
    }
    return model;
  }

  @override
  Future<List<Ingredient>> getSuggestedIngredients() async {
    return remoteDatasource.getSuggestedIngredients();
  }

  @override
  Future<Recipe> toggleFavorite(String recipeId) async {
    if (_favoriteIds.contains(recipeId)) {
      _favoriteIds.remove(recipeId);
    } else {
      _favoriteIds.add(recipeId);
    }
    final recipe = await getRecipeById(recipeId);
    return recipe!;
  }

  @override
  Future<List<Recipe>> getFavoriteRecipes() async {
    final all = await getRecentRecipes();
    return all.where((r) => _favoriteIds.contains(r.id)).toList();
  }

  @override
  Future<List<Ingredient>> detectIngredientsFromImage(
      List<int> imageBytes) async {
    return remoteDatasource.detectIngredientsFromImage(imageBytes);
  }
}
