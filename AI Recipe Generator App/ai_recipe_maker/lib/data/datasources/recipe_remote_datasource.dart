import '../models/recipe_model.dart';
import '../models/ingredient_model.dart';

/// Abstract definition — swap mock for real HTTP client when ready
abstract class RecipeRemoteDatasource {
  Future<RecipeModel> generateRecipe(List<String> ingredients);
  Future<List<RecipeModel>> getRecentRecipes();
  Future<RecipeModel?> getRecipeById(String id);
  Future<List<IngredientModel>> getSuggestedIngredients();
  Future<List<IngredientModel>> detectIngredientsFromImage(
      List<int> imageBytes);
}

/// Mock implementation with hardcoded data
class RecipeRemoteDatasourceMock implements RecipeRemoteDatasource {
  static final List<RecipeModel> _mockRecipes = [
    RecipeModel(
      id: '1',
      name: 'Veggie Stir Fry',
      imageUrl:
          'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=600',
      preparationTimeMinutes: 28,
      servings: 3,
      difficulty: 'Easy',
      categories: ['Quick & Easy', 'Vegetarian', 'Healthy'],
      ingredients: [
        '2 cups broccoli florets',
        '1 red bell pepper, sliced',
        '1 yellow bell pepper, sliced',
        '3 garlic cloves, minced',
        '1 medium onion, sliced',
        '2 tomatoes, diced',
        '3 tbsp soy sauce',
        '1 tbsp sesame oil',
        '1 tsp ginger, grated',
        '2 tbsp vegetable oil',
        'Salt and pepper to taste',
        'Sesame seeds for garnish',
      ],
      steps: [
        RecipeStepModel(
          stepNumber: 1,
          description:
              'Wash and prepare all vegetables. Cut broccoli into small florets, slice bell peppers, dice tomatoes, mince garlic and grate ginger.',
        ),
        RecipeStepModel(
          stepNumber: 2,
          description:
              'Heat vegetable oil in a large wok or skillet over high heat until shimmering.',
        ),
        RecipeStepModel(
          stepNumber: 3,
          description:
              'Add garlic and ginger, stir-fry for 30 seconds until fragrant.',
        ),
        RecipeStepModel(
          stepNumber: 4,
          description:
              'Add onions and bell peppers. Stir-fry for 2–3 minutes until slightly softened.',
        ),
        RecipeStepModel(
          stepNumber: 5,
          description:
              'Add broccoli and tomatoes. Stir-fry for another 3–4 minutes.',
        ),
        RecipeStepModel(
          stepNumber: 6,
          description:
              'Pour in soy sauce and sesame oil. Toss everything together and cook for 1 more minute.',
        ),
        RecipeStepModel(
          stepNumber: 7,
          description:
              'Season with salt and pepper. Garnish with sesame seeds and serve hot.',
        ),
      ],
      isFavorite: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    RecipeModel(
      id: '2',
      name: 'Chicken Fried Rice',
      imageUrl:
          'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=600',
      preparationTimeMinutes: 35,
      servings: 4,
      difficulty: 'Medium',
      categories: ['Chicken', 'Quick & Easy'],
      ingredients: [
        '2 cups cooked rice (day-old preferred)',
        '300g chicken breast, diced',
        '3 garlic cloves, minced',
        '1 onion, diced',
        '2 eggs',
        '1 cup mixed vegetables',
        '3 tbsp soy sauce',
        '1 tbsp oyster sauce',
        '2 tbsp sesame oil',
        'Spring onions for garnish',
        'Salt and pepper to taste',
      ],
      steps: [
        RecipeStepModel(
          stepNumber: 1,
          description:
              'Season chicken with salt, pepper, and 1 tbsp soy sauce. Set aside.',
        ),
        RecipeStepModel(
          stepNumber: 2,
          description:
              'Heat oil in a wok. Cook chicken until golden. Remove and set aside.',
        ),
        RecipeStepModel(
          stepNumber: 3,
          description: 'In the same wok, sauté garlic and onion until golden.',
        ),
        RecipeStepModel(
          stepNumber: 4,
          description: 'Push veggies to side, scramble eggs in the center.',
        ),
        RecipeStepModel(
          stepNumber: 5,
          description:
              'Add rice, breaking up any clumps. Stir-fry on high heat.',
        ),
        RecipeStepModel(
          stepNumber: 6,
          description:
              'Add back chicken, remaining soy sauce, oyster sauce, and sesame oil. Toss well.',
        ),
        RecipeStepModel(
          stepNumber: 7,
          description: 'Garnish with spring onions and serve immediately.',
        ),
      ],
      isFavorite: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    RecipeModel(
      id: '3',
      name: 'Tomato Basil Soup',
      imageUrl:
          'https://images.unsplash.com/photo-1547592166-23ac45744acd?w=600',
      preparationTimeMinutes: 25,
      servings: 2,
      difficulty: 'Easy',
      categories: ['Vegetarian', 'Healthy'],
      ingredients: [
        '6 ripe tomatoes',
        '1 onion, chopped',
        '4 garlic cloves',
        '1 cup fresh basil leaves',
        '2 cups vegetable broth',
        '1 tbsp olive oil',
        '1 tsp sugar',
        'Salt and pepper to taste',
        '2 tbsp cream (optional)',
        'Croutons for serving',
      ],
      steps: [
        RecipeStepModel(
          stepNumber: 1,
          description:
              'Score tomatoes and roast with garlic at 200°C for 20 min.',
        ),
        RecipeStepModel(
          stepNumber: 2,
          description:
              'Sauté onion in olive oil until translucent, about 5 minutes.',
        ),
        RecipeStepModel(
          stepNumber: 3,
          description:
              'Add roasted tomatoes, garlic, and vegetable broth. Simmer 15 min.',
        ),
        RecipeStepModel(
          stepNumber: 4,
          description: 'Blend until smooth using an immersion blender.',
        ),
        RecipeStepModel(
          stepNumber: 5,
          description: 'Stir in fresh basil, season with salt, pepper, sugar.',
        ),
        RecipeStepModel(
          stepNumber: 6,
          description: 'Swirl in cream if desired. Serve with croutons.',
        ),
      ],
      isFavorite: false,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  static final List<IngredientModel> _mockSuggestions = [
    IngredientModel(id: 's1', name: 'Chicken', isSelected: true),
    IngredientModel(id: 's2', name: 'Salt', isSelected: false),
    IngredientModel(id: 's3', name: 'Pepper', isSelected: false),
    IngredientModel(id: 's4', name: 'Cheese', isSelected: false),
    IngredientModel(id: 's5', name: 'Broccoli', isSelected: false),
    IngredientModel(id: 's6', name: 'Carrot', isSelected: false),
    IngredientModel(id: 's7', name: 'Potato', isSelected: false),
    IngredientModel(id: 's8', name: 'Mushroom', isSelected: false),
  ];

  @override
  Future<RecipeModel> generateRecipe(List<String> ingredients) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));
    // Return the veggie stir fry as mock generated recipe
    return _mockRecipes.first;
  }

  @override
  Future<List<RecipeModel>> getRecentRecipes() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockRecipes;
  }

  @override
  Future<RecipeModel?> getRecipeById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _mockRecipes.firstWhere((r) => r.id == id);
    } catch (_) {
      return _mockRecipes.first;
    }
  }

  @override
  Future<List<IngredientModel>> getSuggestedIngredients() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _mockSuggestions;
  }

  @override
  Future<List<IngredientModel>> detectIngredientsFromImage(
      List<int> imageBytes) async {
    await Future.delayed(const Duration(seconds: 1));
    return [
      IngredientModel(id: 'd1', name: 'Tomato', isSelected: true),
      IngredientModel(id: 'd2', name: 'Red Bell Pepper', isSelected: true),
      IngredientModel(id: 'd3', name: 'Yellow Bell Pepper', isSelected: true),
      IngredientModel(id: 'd4', name: 'Broccoli', isSelected: true),
      IngredientModel(id: 'd5', name: 'Garlic', isSelected: true),
      IngredientModel(id: 'd6', name: 'Onion', isSelected: true),
    ];
  }
}
