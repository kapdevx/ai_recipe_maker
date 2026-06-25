import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/router/app_router.dart';
import '../../providers/ingredients_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/ingredients/ingredient_tag.dart';
import '../../widgets/ingredients/voice_input_card.dart';

class IngredientsScreen extends ConsumerStatefulWidget {
  const IngredientsScreen({super.key});

  @override
  ConsumerState<IngredientsScreen> createState() => _IngredientsScreenState();
}

class _IngredientsScreenState extends ConsumerState<IngredientsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _addIngredientFromSearch() {
    final text = _searchController.text.trim();
    if (text.isNotEmpty) {
      ref
          .read(selectedIngredientsProvider.notifier)
          .addIngredientByName(text);
      _searchController.clear();
    }
  }

  Future<void> _onGenerate() async {
    final ingredients =
        ref.read(selectedIngredientsProvider.notifier).names;
    if (ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one ingredient')),
      );
      return;
    }
    await ref.read(generateRecipeProvider.notifier).generate(ingredients);
    if (mounted) {
      context.push('${AppRoutes.recipeDetail}?id=1');
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIngredients = ref.watch(selectedIngredientsProvider);
    final suggestedAsync = ref.watch(suggestedIngredientsProvider);
    final generateState = ref.watch(generateRecipeProvider);
    final isLoading =
        generateState.status == GenerateRecipeStatus.loading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Enter Ingredients',
          style: GoogleFonts.inter(
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // Search bar
                  AppTextField(
                    controller: _searchController,
                    hintText: 'Search Ingredients...',
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(Icons.search_rounded,
                          color: AppColors.textHint, size: 22),
                    ),
                    suffixIcon: GestureDetector(
                      onTap: _addIngredientFromSearch,
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(Icons.add_circle_rounded,
                            color: AppColors.primaryGreen, size: 22),
                      ),
                    ),
                    onSubmitted: (_) => _addIngredientFromSearch(),
                  ),

                  const SizedBox(height: 24),

                  // Your Ingredients
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Your Ingredients',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => ref
                            .read(selectedIngredientsProvider.notifier)
                            .clearAll(),
                        child: Text(
                          'Clear All',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.pinkRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (selectedIngredients.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundLightGreen.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.lightGreen.withOpacity(0.3)),
                      ),
                      child: Text(
                        'No ingredients added yet.\nSearch and add ingredients above.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: selectedIngredients
                          .map(
                            (ing) => IngredientTag(
                              ingredient: ing,
                              onRemove: () => ref
                                  .read(selectedIngredientsProvider.notifier)
                                  .removeIngredient(ing.id),
                            ),
                          )
                          .toList(),
                    ),

                  const SizedBox(height: 24),

                  // Dashed generate button
                  DashedButton(
                    label: 'Generate Recipe',
                    icon: const Icon(Icons.auto_awesome_rounded,
                        color: AppColors.primaryGreen, size: 18),
                    onPressed: isLoading ? null : _onGenerate,
                  ),

                  const SizedBox(height: 24),

                  // Suggested Ingredients
                  Text(
                    'Suggested Ingredients',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  suggestedAsync.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primaryGreen),
                    ),
                    error: (_, __) =>
                        const Text('Could not load suggestions'),
                    data: (suggestions) => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: suggestions.map((ing) {
                        final alreadyAdded = selectedIngredients
                            .any((s) => s.name == ing.name);
                        return GestureDetector(
                          onTap: alreadyAdded
                              ? null
                              : () => ref
                                  .read(selectedIngredientsProvider.notifier)
                                  .addIngredient(ing),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: alreadyAdded
                                  ? AppColors.primaryGreen
                                  : AppColors.white,
                              borderRadius: BorderRadius.circular(50),
                              border: Border.all(
                                color: alreadyAdded
                                    ? AppColors.primaryGreen
                                    : AppColors.divider,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  ing.name,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: alreadyAdded
                                        ? AppColors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  alreadyAdded
                                      ? Icons.check_rounded
                                      : Icons.add_rounded,
                                  size: 14,
                                  color: alreadyAdded
                                      ? AppColors.white
                                      : AppColors.primaryGreen,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Voice input card
                  VoiceInputCard(
                    onMicTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Voice input activated'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // Bottom Continue button
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(
                AppDimensions.screenPadding,
                12,
                AppDimensions.screenPadding,
                24),
            child: AppButton(
              label: selectedIngredients.isEmpty
                  ? 'Continue'
                  : 'Continue (${selectedIngredients.length} Ingredients) →',
              isLoading: isLoading,
              onPressed: isLoading ? null : _onGenerate,
            ),
          ),
        ],
      ),
    );
  }
}
