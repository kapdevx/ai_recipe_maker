import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';

class VoiceInputCard extends StatefulWidget {
  final VoidCallback? onMicTap;

  const VoiceInputCard({super.key, this.onMicTap});

  @override
  State<VoiceInputCard> createState() => _VoiceInputCardState();
}

class _VoiceInputCardState extends State<VoiceInputCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 1),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Waveform visualizer
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Use Voice Input',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                _WaveformWidget(animation: _scaleAnimation),
                const SizedBox(height: 6),
                Text(
                  'Speak your ingredients',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Mic button
          GestureDetector(
            onTap: widget.onMicTap,
            child: Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: AppColors.primaryGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mic_rounded,
                color: AppColors.white,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveformWidget extends StatelessWidget {
  final Animation<double> animation;

  const _WaveformWidget({required this.animation});

  @override
  Widget build(BuildContext context) {
    const barCount = 20;
    final heights = [
      10.0, 20.0, 14.0, 24.0, 10.0, 18.0, 28.0, 12.0, 22.0, 16.0,
      10.0, 20.0, 14.0, 24.0, 10.0, 18.0, 28.0, 12.0, 22.0, 16.0,
    ];

    return AnimatedBuilder(
      animation: animation,
      builder: (_, __) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(barCount, (i) {
            final scale = i % 3 == 0
                ? animation.value
                : i % 3 == 1
                    ? (1.0 - (animation.value - 0.9) * 5).clamp(0.6, 1.0)
                    : animation.value * 0.8 + 0.2;
            return Container(
              width: 3,
              height: heights[i] * scale,
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withOpacity(0.5 + scale * 0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        );
      },
    );
  }
}
