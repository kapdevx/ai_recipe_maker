import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/ingredients/ingredients_screen.dart';
import '../../presentation/screens/upload/upload_screen.dart';
import '../../presentation/screens/recipe_detail/recipe_detail_screen.dart';
import '../../presentation/screens/search/search_screen.dart';
import '../../presentation/screens/favorites/favorites_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String ingredients = '/ingredients';
  static const String upload = '/upload';
  static const String recipeDetail = '/recipe-detail';
  static const String search = '/search';
  static const String favorites = '/favorites';
  static const String profile = '/profile';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  debugLogDiagnostics: false,
  routes: [
    GoRoute(
      path: AppRoutes.home,
      name: 'home',
      pageBuilder: (context, state) => _buildPage(
        state,
        const HomeScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.ingredients,
      name: 'ingredients',
      pageBuilder: (context, state) => _buildPage(
        state,
        const IngredientsScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.upload,
      name: 'upload',
      pageBuilder: (context, state) => _buildPage(
        state,
        const UploadScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.recipeDetail,
      name: 'recipeDetail',
      pageBuilder: (context, state) {
        final recipeId = state.uri.queryParameters['id'] ?? '';
        return _buildPage(
          state,
          RecipeDetailScreen(recipeId: recipeId),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.search,
      name: 'search',
      pageBuilder: (context, state) => _buildPage(
        state,
        const SearchScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.favorites,
      name: 'favorites',
      pageBuilder: (context, state) => _buildPage(
        state,
        const FavoritesScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.profile,
      name: 'profile',
      pageBuilder: (context, state) => _buildPage(
        state,
        const ProfileScreen(),
      ),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text('Page not found: ${state.error}'),
    ),
  ),
);

CustomTransitionPage<void> _buildPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 200),
  );
}
