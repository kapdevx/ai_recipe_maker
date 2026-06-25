import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/router/app_router.dart';
import '../../../domain/entities/recipe.dart';
import '../../providers/recipe_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/recipe_detail/recipe_stats_row.dart';
import '../../widgets/recipe_detail/instruction_step.dart';

class RecipeDetailScreen extends ConsumerWidget {
  final String recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipeAsync =
        ref.watch(recipeDetailProvider(recipeId.isEmpty ? '1' : recipeId));

    // Also check generate state for freshly generated recipe
    final generateState = ref.watch(generateRecipeProvider);
    final recipe = generateState.recipe ?? recipeAsync.value;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: recipeAsync.when(
        loading: () {
          // Show content if we already have a recipe from generate state
          if (recipe != null) {
            return _buildContent(context, ref, recipe!);
          }
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryGreen),
          );
        },
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (fetchedRecipe) {
          final displayRecipe = recipe ?? fetchedRecipe;
          if (displayRecipe == null) {
            return const Center(child: Text('Recipe not found'));
          }
          return _buildContent(context, ref, displayRecipe);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, Recipe recipe) {
    return CustomScrollView(
      slivers: [
        // Sticky image app bar
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          backgroundColor: AppColors.white,
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.white.withOpacity(0.9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_ios_rounded,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: GestureDetector(
                onTap: () async {
                  await ref
                      .read(favoritesProvider.notifier)
                      .toggleFavorite(recipe.id);
                },
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    recipe.isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: recipe.isFavorite
                        ? AppColors.pinkRed
                        : AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          title: Text(
            'Your Recipe',
            style: GoogleFonts.inter(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          centerTitle: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Image.network(
              recipe.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.backgroundLightGreen,
                child: const Icon(
                  Icons.restaurant_rounded,
                  color: AppColors.primaryGreen,
                  size: 64,
                ),
              ),
            ),
          ),
        ),

        // Content
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),

                  // Recipe name + tags
                  Text(
                    recipe.name,
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Category chips
                  Wrap(
                    spacing: 8,
                    children: recipe.categories
                        .map((cat) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.backgroundLightGreen,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Text(
                                cat,
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.primaryGreen,
                                ),
                              ),
                            ))
                        .toList(),
                  ),

                  const SizedBox(height: 20),

                  // Stats row
                  RecipeStatsRow(
                    preparationMinutes: recipe.preparationTimeMinutes,
                    servings: recipe.servings,
                    difficulty: recipe.difficulty,
                  ),

                  const SizedBox(height: 28),

                  // Ingredients
                  Text(
                    'Ingredients',
                    style: GoogleFonts.inter(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),

                  _buildIngredientsGrid(recipe.ingredients),

                  const SizedBox(height: 28),

                  // Steps
                  Text(
                    'Step by Step Instructions',
                    style: GoogleFonts.inter(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: recipe.steps.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 16),
                    itemBuilder: (_, index) {
                      final step = recipe.steps[index];
                      return InstructionStep(
                        stepNumber: step.stepNumber,
                        description: step.description,
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  // Save + Share
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Save Recipe',
                          variant: AppButtonVariant.outlined,
                          leadingIcon: const Icon(
                              Icons.bookmark_border_rounded,
                              size: 18,
                              color: AppColors.primaryGreen),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Recipe saved!')),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButton(
                          label: 'Share Recipe',
                          variant: AppButtonVariant.outlined,
                          leadingIcon: const Icon(Icons.share_rounded,
                              size: 18,
                              color: AppColors.primaryGreen),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Sharing recipe...')),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  AppButton(
                    label: 'Generate Another Recipe',
                    leadingIcon: const Icon(Icons.auto_awesome_rounded,
                        size: 18, color: AppColors.white),
                    onPressed: () {
                      ref.read(generateRecipeProvider.notifier).reset();
                      context.go(AppRoutes.ingredients);
                    },
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIngredientsGrid(List<String> ingredients) {
    final half = (ingredients.length / 2).ceil();
    final leftItems = ingredients.sublist(0, half);
    final rightItems = ingredients.sublist(half);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildIngredientColumn(leftItems)),
        const SizedBox(width: 16),
        Expanded(child: _buildIngredientColumn(rightItems)),
      ],
    );
  }

  Widget _buildIngredientColumn(List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
