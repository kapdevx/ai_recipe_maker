import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';

class HomeCategoryChip extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final bool isSelected;
  final VoidCallback? onTap;

  const HomeCategoryChip({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? textColor : backgroundColor,
          borderRadius: BorderRadius.circular(50),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isSelected ? AppColors.white : textColor,
          ),
        ),
      ),
    );
  }
}

class CategoryData {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const CategoryData({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  static const List<CategoryData> all = [
    CategoryData(
      label: 'Quick & Easy',
      backgroundColor: AppColors.backgroundLightGreen,
      textColor: AppColors.primaryGreen,
    ),
    CategoryData(
      label: 'Vegetarian',
      backgroundColor: AppColors.backgroundLightGreen,
      textColor: AppColors.accentGreen,
    ),
    CategoryData(
      label: 'Chicken',
      backgroundColor: AppColors.orangeLight,
      textColor: AppColors.orange,
    ),
    CategoryData(
      label: 'Healthy',
      backgroundColor: AppColors.pinkLight,
      textColor: AppColors.pinkRed,
    ),
  ];
}
