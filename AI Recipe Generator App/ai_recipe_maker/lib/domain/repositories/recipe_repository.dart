import '../entities/recipe.dart';
import '../entities/ingredient.dart';

abstract class RecipeRepository {
  /// Generate a recipe from a list of ingredient names
  Future<Recipe> generateRecipe(List<String> ingredients);

  /// Get recent/conversation recipes
  Future<List<Recipe>> getRecentRecipes();

  /// Get a recipe by ID
  Future<Recipe?> getRecipeById(String id);

  /// Get suggested ingredients
  Future<List<Ingredient>> getSuggestedIngredients();

  /// Toggle favorite status for a recipe
  Future<Recipe> toggleFavorite(String recipeId);

  /// Get all favorite recipes
  Future<List<Recipe>> getFavoriteRecipes();

  /// Detect ingredients from image bytes
  Future<List<Ingredient>> detectIngredientsFromImage(List<int> imageBytes);
}
