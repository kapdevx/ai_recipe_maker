import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/router/app_router.dart';
import '../../providers/recipe_provider.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/bottom_nav_bar.dart';
import '../../widgets/home/recipe_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recipesAsync = ref.watch(recentRecipesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Search Recipes',
          style: GoogleFonts.inter(
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(
                AppDimensions.screenPadding,
                8,
                AppDimensions.screenPadding,
                16),
            child: AppTextField(
              controller: _controller,
              hintText: 'Search recipes or ingredients...',
              prefixIcon: const Padding(
                padding: EdgeInsets.all(12),
                child: Icon(Icons.search_rounded,
                    color: AppColors.textHint, size: 22),
              ),
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
            ),
          ),
          Expanded(
            child: recipesAsync.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primaryGreen)),
              error: (e, _) => Center(child: Text('$e')),
              data: (recipes) {
                final filtered = _query.isEmpty
                    ? recipes
                    : recipes
                        .where((r) =>
                            r.name.toLowerCase().contains(_query) ||
                            r.categories
                                .any((c) => c.toLowerCase().contains(_query)))
                        .toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off_rounded,
                            color: AppColors.textHint, size: 48),
                        const SizedBox(height: 12),
                        Text(
                          'No recipes found',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(AppDimensions.screenPadding),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) => RecipeCard(
                    recipe: filtered[i],
                    onTap: () => context.push(
                        '${AppRoutes.recipeDetail}?id=${filtered[i].id}'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(),
    );
  }
}
