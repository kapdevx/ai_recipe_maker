import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/recipe_remote_datasource.dart';
import '../../data/repositories/recipe_repository_impl.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/repositories/recipe_repository.dart';
import '../../domain/usecases/generate_recipe.dart';
import '../../domain/usecases/get_recent_recipes.dart';

// ---------------------------------------------------------------------------
// Infrastructure providers
// ---------------------------------------------------------------------------

final recipeRemoteDatasourceProvider = Provider<RecipeRemoteDatasource>(
  (ref) => RecipeRemoteDatasourceMock(),
);

final recipeRepositoryProvider = Provider<RecipeRepository>(
  (ref) => RecipeRepositoryImpl(
    remoteDatasource: ref.read(recipeRemoteDatasourceProvider),
  ),
);

// ---------------------------------------------------------------------------
// Use-case providers
// ---------------------------------------------------------------------------

final generateRecipeUseCaseProvider = Provider<GenerateRecipe>(
  (ref) => GenerateRecipe(ref.read(recipeRepositoryProvider)),
);

final getRecentRecipesUseCaseProvider = Provider<GetRecentRecipes>(
  (ref) => GetRecentRecipes(ref.read(recipeRepositoryProvider)),
);

// ---------------------------------------------------------------------------
// State notifiers
// ---------------------------------------------------------------------------

class RecentRecipesNotifier extends AsyncNotifier<List<Recipe>> {
  @override
  Future<List<Recipe>> build() async {
    return ref.read(getRecentRecipesUseCaseProvider).call();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(getRecentRecipesUseCaseProvider).call(),
    );
  }
}

final recentRecipesProvider =
    AsyncNotifierProvider<RecentRecipesNotifier, List<Recipe>>(
  RecentRecipesNotifier.new,
);

// ---------------------------------------------------------------------------
// Generate-recipe state
// ---------------------------------------------------------------------------

enum GenerateRecipeStatus { idle, loading, success, error }

class GenerateRecipeState {
  final GenerateRecipeStatus status;
  final Recipe? recipe;
  final String? errorMessage;

  const GenerateRecipeState({
    this.status = GenerateRecipeStatus.idle,
    this.recipe,
    this.errorMessage,
  });

  GenerateRecipeState copyWith({
    GenerateRecipeStatus? status,
    Recipe? recipe,
    String? errorMessage,
  }) {
    return GenerateRecipeState(
      status: status ?? this.status,
      recipe: recipe ?? this.recipe,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class GenerateRecipeNotifier extends Notifier<GenerateRecipeState> {
  @override
  GenerateRecipeState build() => const GenerateRecipeState();

  Future<void> generate(List<String> ingredients) async {
    state = state.copyWith(status: GenerateRecipeStatus.loading);
    try {
      final recipe =
          await ref.read(generateRecipeUseCaseProvider).call(ingredients);
      state = state.copyWith(
        status: GenerateRecipeStatus.success,
        recipe: recipe,
      );
    } catch (e) {
      state = state.copyWith(
        status: GenerateRecipeStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  void reset() {
    state = const GenerateRecipeState();
  }
}

final generateRecipeProvider =
    NotifierProvider<GenerateRecipeNotifier, GenerateRecipeState>(
  GenerateRecipeNotifier.new,
);

// ---------------------------------------------------------------------------
// Recipe detail provider
// ---------------------------------------------------------------------------

final recipeDetailProvider =
    FutureProvider.family<Recipe?, String>((ref, id) async {
  final repo = ref.read(recipeRepositoryProvider);
  return repo.getRecipeById(id);
});

// ---------------------------------------------------------------------------
// Favorites
// ---------------------------------------------------------------------------

class FavoritesNotifier extends AsyncNotifier<List<Recipe>> {
  @override
  Future<List<Recipe>> build() async {
    return ref.read(recipeRepositoryProvider).getFavoriteRecipes();
  }

  Future<void> toggleFavorite(String recipeId) async {
    await ref.read(recipeRepositoryProvider).toggleFavorite(recipeId);
    state = await AsyncValue.guard(
      () => ref.read(recipeRepositoryProvider).getFavoriteRecipes(),
    );
    // Refresh recent list too
    ref.invalidate(recentRecipesProvider);
  }
}

final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, List<Recipe>>(
  FavoritesNotifier.new,
);
