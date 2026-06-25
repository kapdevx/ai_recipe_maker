import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/ingredient.dart';
import '../../domain/usecases/get_suggested_ingredients.dart';
import 'recipe_provider.dart';

// ---------------------------------------------------------------------------
// Use-case provider
// ---------------------------------------------------------------------------

final getSuggestedIngredientsUseCaseProvider =
    Provider<GetSuggestedIngredients>(
  (ref) => GetSuggestedIngredients(ref.read(recipeRepositoryProvider)),
);

// ---------------------------------------------------------------------------
// Selected ingredients (user's basket)
// ---------------------------------------------------------------------------

class SelectedIngredientsNotifier extends Notifier<List<Ingredient>> {
  static const List<Ingredient> _initialIngredients = [
    Ingredient(id: 'i1', name: 'Chicken'),
    Ingredient(id: 'i2', name: 'Rice'),
    Ingredient(id: 'i3', name: 'Garlic'),
    Ingredient(id: 'i4', name: 'Onion'),
    Ingredient(id: 'i5', name: 'Tomato'),
    Ingredient(id: 'i6', name: 'Bell Pepper'),
  ];

  @override
  List<Ingredient> build() => List.from(_initialIngredients);

  void addIngredient(Ingredient ingredient) {
    if (!state.any((i) => i.id == ingredient.id)) {
      state = [...state, ingredient];
    }
  }

  void addIngredientByName(String name) {
    final id = 'custom_${DateTime.now().millisecondsSinceEpoch}';
    final ingredient = Ingredient(id: id, name: name);
    addIngredient(ingredient);
  }

  void removeIngredient(String id) {
    state = state.where((i) => i.id != id).toList();
  }

  void clearAll() {
    state = [];
  }

  void setFromDetected(List<Ingredient> ingredients) {
    state = ingredients;
  }

  List<String> get names => state.map((i) => i.name).toList();
}

final selectedIngredientsProvider =
    NotifierProvider<SelectedIngredientsNotifier, List<Ingredient>>(
  SelectedIngredientsNotifier.new,
);

// ---------------------------------------------------------------------------
// Suggested ingredients
// ---------------------------------------------------------------------------

final suggestedIngredientsProvider =
    FutureProvider<List<Ingredient>>((ref) async {
  return ref.read(getSuggestedIngredientsUseCaseProvider).call();
});

// ---------------------------------------------------------------------------
// Detected ingredients (from image upload)
// ---------------------------------------------------------------------------

class DetectedIngredientsNotifier extends AsyncNotifier<List<Ingredient>> {
  @override
  Future<List<Ingredient>> build() async => [];

  Future<void> detectFromImage(List<int> imageBytes) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(recipeRepositoryProvider)
          .detectIngredientsFromImage(imageBytes),
    );
  }

  void toggleIngredient(String id) {
    state.whenData((ingredients) {
      state = AsyncData(
        ingredients
            .map((i) => i.id == id ? i.copyWith(isSelected: !i.isSelected) : i)
            .toList(),
      );
    });
  }

  void reset() {
    state = const AsyncData([]);
  }
}

final detectedIngredientsProvider =
    AsyncNotifierProvider<DetectedIngredientsNotifier, List<Ingredient>>(
  DetectedIngredientsNotifier.new,
);
