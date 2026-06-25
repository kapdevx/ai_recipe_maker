import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/router/app_router.dart';
import '../../../domain/entities/recipe.dart';
import '../../providers/recipe_provider.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/bottom_nav_bar.dart';
import '../../widgets/home/input_method_card.dart';
import '../../widgets/home/recipe_card.dart';
import '../../widgets/home/category_chip.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedCategoryIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recentRecipes = ref.watch(recentRecipesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(child: _buildSearchBar()),
          SliverToBoxAdapter(child: _buildInputMethods()),
          SliverToBoxAdapter(child: _buildGenerateButton()),
          SliverToBoxAdapter(child: _buildRecentSection(recentRecipes)),
          SliverToBoxAdapter(child: _buildCategorySection()),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.white,
      elevation: 0,
      titleSpacing: AppDimensions.screenPadding,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.backgroundLightGreen,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.restaurant_rounded,
              color: AppColors.primaryGreen,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'AI Recipe Maker',
            style: GoogleFonts.inter(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
      actions: [
        Stack(
          children: [
            IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.notifications_rounded,
                color: AppColors.textPrimary,
              ),
            ),
            Positioned(
              right: 10,
              top: 10,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.orange,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppDimensions.screenPadding, 24, AppDimensions.screenPadding, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome Back, Chef! 👋',
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'What would you like to cook today?',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppDimensions.screenPadding, 20, AppDimensions.screenPadding, 0),
      child: AppTextField(
        controller: _searchController,
        hintText: 'Enter ingredients (e.g vegetable, rice)',
        prefixIcon: const Padding(
          padding: EdgeInsets.all(12),
          child: Icon(Icons.search_rounded,
              color: AppColors.textHint, size: 22),
        ),
        suffixIcon: Padding(
          padding: const EdgeInsets.all(10),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.backgroundLightGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.tune_rounded,
              color: AppColors.primaryGreen,
              size: 18,
            ),
          ),
        ),
        onTap: () => context.push(AppRoutes.ingredients),
        readOnly: true,
      ),
    );
  }

  Widget _buildInputMethods() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppDimensions.screenPadding, 16, AppDimensions.screenPadding, 0),
      child: Row(
        children: [
          Expanded(
            child: InputMethodCard(
              icon: Icons.mic_rounded,
              title: 'Voice Input',
              subtitle: 'Speak your ingredients',
              tintColor: AppColors.primaryGreen,
              iconBgColor: AppColors.backgroundLightGreen,
              onTap: () => context.push(AppRoutes.ingredients),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: InputMethodCard(
              icon: Icons.cloud_upload_rounded,
              title: 'Upload Image',
              subtitle: 'Snap or pick a photo',
              tintColor: AppColors.accentGreen,
              iconBgColor: AppColors.backgroundLightGreen,
              onTap: () => context.push(AppRoutes.upload),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenerateButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppDimensions.screenPadding, 16, AppDimensions.screenPadding, 0),
      child: ElevatedButton.icon(
        onPressed: () => context.push(AppRoutes.ingredients),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: AppColors.white,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        icon: const Icon(Icons.auto_awesome_rounded, size: 20),
        label: Text(
          'Generate Recipe',
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildRecentSection(AsyncValue<List<Recipe>> recentRecipes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppDimensions.screenPadding, 24, AppDimensions.screenPadding, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Conversation',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Text(
                  'See All',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 190,
          child: recentRecipes.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.primaryGreen),
            ),
            error: (err, _) => Center(child: Text('Error: $err')),
            data: (recipes) => ListView.separated(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.screenPadding),
              scrollDirection: Axis.horizontal,
              itemCount: recipes.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return RecipeCard(
                  recipe: recipe,
                  width: 155,
                  onTap: () => context.push(
                    '${AppRoutes.recipeDetail}?id=${recipe.id}',
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppDimensions.screenPadding, 24, AppDimensions.screenPadding, 0),
          child: Text(
            'Browse by Category',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.screenPadding),
            scrollDirection: Axis.horizontal,
            itemCount: CategoryData.all.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = CategoryData.all[index];
              return HomeCategoryChip(
                label: cat.label,
                backgroundColor: cat.backgroundColor,
                textColor: cat.textColor,
                isSelected: _selectedCategoryIndex == index,
                onTap: () {
                  setState(() => _selectedCategoryIndex = index);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
