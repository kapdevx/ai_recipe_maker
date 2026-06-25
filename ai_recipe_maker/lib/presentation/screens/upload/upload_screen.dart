import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/router/app_router.dart';
import '../../../domain/entities/ingredient.dart';
import '../../providers/ingredients_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../widgets/common/app_button.dart';

class UploadScreen extends ConsumerStatefulWidget {
  const UploadScreen({super.key});

  @override
  ConsumerState<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends ConsumerState<UploadScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedFile;
  bool _isEditing = false;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(source: source, imageQuality: 85);
      if (file == null) return;
      setState(() => _pickedFile = file);

      final bytes = await file.readAsBytes();
      await ref
          .read(detectedIngredientsProvider.notifier)
          .detectFromImage(bytes);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not pick image: $e')),
        );
      }
    }
  }

  Future<void> _onGenerate() async {
    final detectedState = ref.read(detectedIngredientsProvider);
    detectedState.whenData((ingredients) {
      final selected = ingredients
          .where((i) => i.isSelected)
          .map((i) => i.name)
          .toList();
      if (selected.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please select at least one ingredient')),
        );
        return;
      }
      ref.read(selectedIngredientsProvider.notifier).setFromDetected(
            ingredients.where((i) => i.isSelected).toList(),
          );
    });
    await ref.read(generateRecipeProvider.notifier).generate(
          ref.read(selectedIngredientsProvider.notifier).names,
        );
    if (mounted) {
      context.push('${AppRoutes.recipeDetail}?id=1');
    }
  }

  @override
  Widget build(BuildContext context) {
    final detectedAsync = ref.watch(detectedIngredientsProvider);
    final hasImage = _pickedFile != null;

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
          'Upload Ingredients',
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

                  // Camera / Gallery buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickImage(ImageSource.camera),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryGreen,
                            side: const BorderSide(
                                color: AppColors.primaryGreen, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                          ),
                          icon: const Icon(Icons.camera_alt_rounded, size: 20),
                          label: Text(
                            'Camera',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryGreen,
                            side: const BorderSide(
                                color: AppColors.primaryGreen, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                          ),
                          icon: const Icon(Icons.photo_library_rounded,
                              size: 20),
                          label: Text(
                            'Gallery',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Image Preview section
                  Text(
                    'Image Preview',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: double.infinity,
                      height: 220,
                      color: AppColors.backgroundLightGreen,
                      child: hasImage
                          ? Image.file(
                              File(_pickedFile!.path),
                              fit: BoxFit.cover,
                            )
                          : _buildImagePlaceholder(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Detected ingredients
                  _buildDetectedIngredients(detectedAsync),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // Bottom buttons
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(
                AppDimensions.screenPadding,
                12,
                AppDimensions.screenPadding,
                24),
            child: detectedAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primaryGreen),
              ),
              error: (_, __) => const SizedBox.shrink(),
              data: (ingredients) => ingredients.isEmpty
                  ? const SizedBox.shrink()
                  : Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: 'Retake',
                            variant: AppButtonVariant.outlined,
                            onPressed: () {
                              setState(() => _pickedFile = null);
                              ref
                                  .read(detectedIngredientsProvider.notifier)
                                  .reset();
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppButton(
                            label: 'Generate Recipe →',
                            onPressed: _onGenerate,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.surfaceGreen,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.add_photo_alternate_rounded,
            color: AppColors.primaryGreen,
            size: 32,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Tap Camera or Gallery\nto add an image',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildDetectedIngredients(
      AsyncValue<List<Ingredient>> detectedAsync) {
    return detectedAsync.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detecting ingredients...',
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child:
                CircularProgressIndicator(color: AppColors.primaryGreen),
          ),
        ],
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (ingredients) {
        if (ingredients.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      'Your Ingredients',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => setState(() => _isEditing = !_isEditing),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundLightGreen,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _isEditing ? 'Done' : 'Edit',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: ingredients.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, index) {
                final ing = ingredients[index];
                return _IngredientCheckRow(
                  name: ing.name,
                  isSelected: ing.isSelected,
                  onToggle: () => ref
                      .read(detectedIngredientsProvider.notifier)
                      .toggleIngredient(ing.id),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _IngredientCheckRow extends StatelessWidget {
  final String name;
  final bool isSelected;
  final VoidCallback onToggle;

  const _IngredientCheckRow({
    required this.name,
    required this.isSelected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isSelected ? AppColors.primaryGreen : AppColors.divider,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryGreen
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryGreen
                      : AppColors.textHint,
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check_rounded,
                      size: 14, color: AppColors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Text(
              name,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
