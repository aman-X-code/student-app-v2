// lib/presentation/widgets/notice_detail_modal.dart

import 'dart:ui';
import 'package:flutter/material.dart';

class NoticeDetailModal extends StatefulWidget {
  final String category;
  final String title;
  final String date;
  final String content;
  final String iconAsset;

  const NoticeDetailModal({
    super.key,
    required this.category,
    required this.title,
    required this.date,
    required this.content,
    required this.iconAsset,
  });

  static Future<void> show(
    BuildContext context, {
    required String category,
    required String title,
    required String date,
    required String content,
    required String iconAsset,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Notice Detail',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (context, animation, secondaryAnimation) {
        return NoticeDetailModal(
          category: category,
          title: title,
          date: date,
          content: content,
          iconAsset: iconAsset,
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        // Custom curve for dramatic entrance
        final slideAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutExpo,
        );

        final scaleAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
        );

        // Blur appears instantly, only modal animates
        return Stack(
          children: [
            // Instant blur background
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                color: Colors.black.withValues(alpha: 0.3),
              ),
            ),
            // Animated modal - slides from bottom with depth
            SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 1.2), // Start from below screen
                end: Offset.zero,
              ).animate(slideAnimation),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.85, end: 1.0).animate(
                  scaleAnimation,
                ),
                child: FadeTransition(
                  opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
                    ),
                  ),
                  child: child,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  State<NoticeDetailModal> createState() => _NoticeDetailModalState();
}

class _NoticeDetailModalState extends State<NoticeDetailModal>
    with TickerProviderStateMixin {
  late AnimationController _shimmerController;
  late AnimationController _contentController;
  late Animation<double> _headerAnimation;
  late Animation<double> _titleAnimation;
  late Animation<double> _contentAnimation;
  late Animation<double> _buttonAnimation;
  bool _isButtonPressed = false;

  @override
  void initState() {
    super.initState();

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _headerAnimation = CurvedAnimation(
      parent: _contentController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOutCubic),
    );

    _titleAnimation = CurvedAnimation(
      parent: _contentController,
      curve: const Interval(0.1, 0.5, curve: Curves.easeOutCubic),
    );

    _contentAnimation = CurvedAnimation(
      parent: _contentController,
      curve: const Interval(0.2, 0.7, curve: Curves.easeOutCubic),
    );

    _buttonAnimation = CurvedAnimation(
      parent: _contentController,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOutBack),
    );

    _contentController.forward();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'academics':
        return const Color(0xFF6366F1);
      case 'sports':
        return const Color(0xFFEC4899);
      case 'general':
        return const Color(0xFF10B981);
      case 'competition':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF8B5CF6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final categoryColor = _getCategoryColor(widget.category);

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 60),
        constraints: const BoxConstraints(maxWidth: 480),
        child: Stack(
          children: [
            // Animated mesh gradient background orbs
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: Stack(
                  children: [
                    // Orb 1
                    AnimatedBuilder(
                      animation: _shimmerController,
                      builder: (context, child) {
                        return Positioned(
                          top: -100 +
                              (50 * (1 + ((_shimmerController.value * 2) % 1))),
                          right: -80,
                          child: Container(
                            width: 280,
                            height: 280,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  categoryColor.withValues(alpha: 0.4),
                                  categoryColor.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    // Orb 2
                    AnimatedBuilder(
                      animation: _shimmerController,
                      builder: (context, child) {
                        return Positioned(
                          bottom: -120 +
                              (60 *
                                  (1 - ((_shimmerController.value * 1.5) % 1))),
                          left: -100,
                          child: Container(
                            width: 320,
                            height: 320,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  categoryColor.withValues(alpha: 0.3),
                                  categoryColor.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            // Glassmorphic container with animated border
            AnimatedBuilder(
              animation: _shimmerController,
              builder: (context, child) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(40),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDarkMode
                            ? const Color(0xFF1A1A1A).withValues(alpha: 0.85)
                            : Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(
                          color: isDarkMode
                              ? Colors.white.withValues(alpha: 0.1)
                              : Colors.white.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: categoryColor.withValues(alpha: 0.2),
                            blurRadius: 60,
                            offset: const Offset(0, 30),
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 80,
                            offset: const Offset(0, 40),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Shimmer border effect
                          Positioned.fill(
                            child: CustomPaint(
                              painter: ShimmerBorderPainter(
                                progress: _shimmerController.value,
                                color: categoryColor,
                                borderRadius: 40,
                              ),
                            ),
                          ),
                          // Content
                          Material(
                            color: Colors.transparent,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Header with animation
                                FadeTransition(
                                  opacity: _headerAnimation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0, -0.3),
                                      end: Offset.zero,
                                    ).animate(_headerAnimation),
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          28, 28, 20, 24),
                                      child: Row(
                                        children: [
                                          // Icon container
                                          Container(
                                            width: 64,
                                            height: 64,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              gradient: LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: [
                                                  categoryColor.withValues(
                                                      alpha: 0.2),
                                                  categoryColor.withValues(
                                                      alpha: 0.05),
                                                ],
                                              ),
                                              border: Border.all(
                                                color: categoryColor.withValues(
                                                    alpha: 0.3),
                                                width: 1.5,
                                              ),
                                            ),
                                            child: Center(
                                              child: Image.asset(
                                                widget.iconAsset,
                                                width: 32,
                                                height: 32,
                                                errorBuilder: (context, error,
                                                    stackTrace) {
                                                  return Icon(
                                                    Icons.notifications_rounded,
                                                    color: categoryColor,
                                                    size: 32,
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          // Category badge
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: categoryColor.withValues(
                                                  alpha: 0.12),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: categoryColor.withValues(
                                                    alpha: 0.25),
                                                width: 1,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Container(
                                                  width: 6,
                                                  height: 6,
                                                  decoration: BoxDecoration(
                                                    color: categoryColor,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  widget.category.toUpperCase(),
                                                  style: theme
                                                      .textTheme.labelSmall
                                                      ?.copyWith(
                                                    color: categoryColor,
                                                    fontWeight: FontWeight.w700,
                                                    letterSpacing: 1.5,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                // Content with staggered animations
                                Flexible(
                                  child: SingleChildScrollView(
                                    padding:
                                        const EdgeInsets.fromLTRB(28, 0, 28, 0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Title
                                        FadeTransition(
                                          opacity: _titleAnimation,
                                          child: SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(-0.2, 0),
                                              end: Offset.zero,
                                            ).animate(_titleAnimation),
                                            child: Text(
                                              widget.title,
                                              style: theme
                                                  .textTheme.headlineSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                height: 1.25,
                                                fontSize: 26,
                                                letterSpacing: -0.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        // Date
                                        FadeTransition(
                                          opacity: _contentAnimation,
                                          child: SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(-0.2, 0),
                                              end: Offset.zero,
                                            ).animate(_contentAnimation),
                                            child: Row(
                                              children: [
                                                Container(
                                                  padding:
                                                      const EdgeInsets.all(6),
                                                  decoration: BoxDecoration(
                                                    color: isDarkMode
                                                        ? Colors.white
                                                            .withValues(
                                                                alpha: 0.08)
                                                        : Colors.black
                                                            .withValues(
                                                                alpha: 0.05),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: Icon(
                                                    Icons.access_time_rounded,
                                                    size: 14,
                                                    color: theme
                                                        .colorScheme.onSurface
                                                        .withValues(alpha: 0.5),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  widget.date,
                                                  style: theme
                                                      .textTheme.bodySmall
                                                      ?.copyWith(
                                                    color: theme
                                                        .colorScheme.onSurface
                                                        .withValues(alpha: 0.5),
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 24),
                                        // Divider
                                        FadeTransition(
                                          opacity: _contentAnimation,
                                          child: ScaleTransition(
                                            scale: _contentAnimation,
                                            alignment: Alignment.centerLeft,
                                            child: Container(
                                              height: 2,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(1),
                                                gradient: LinearGradient(
                                                  colors: [
                                                    categoryColor.withValues(
                                                        alpha: 0.5),
                                                    categoryColor.withValues(
                                                        alpha: 0.0),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 24),
                                        // Content
                                        FadeTransition(
                                          opacity: _contentAnimation,
                                          child: SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(0, 0.1),
                                              end: Offset.zero,
                                            ).animate(_contentAnimation),
                                            child: Text(
                                              widget.content,
                                              style: theme.textTheme.bodyLarge
                                                  ?.copyWith(
                                                height: 1.7,
                                                fontSize: 16,
                                                color: theme
                                                    .colorScheme.onSurface
                                                    .withValues(alpha: 0.75),
                                                letterSpacing: 0.2,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 32),
                                      ],
                                    ),
                                  ),
                                ),
                                // Interactive button
                                FadeTransition(
                                  opacity: _buttonAnimation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0, 0.5),
                                      end: Offset.zero,
                                    ).animate(_buttonAnimation),
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          28, 0, 28, 28),
                                      child: GestureDetector(
                                        onTapDown: (_) => setState(
                                            () => _isButtonPressed = true),
                                        onTapUp: (_) {
                                          setState(
                                              () => _isButtonPressed = false);
                                          final navigator =
                                              Navigator.of(context);
                                          Future.delayed(
                                              const Duration(milliseconds: 80),
                                              () {
                                            if (mounted) {
                                              navigator.pop();
                                            }
                                          });
                                        },
                                        onTapCancel: () => setState(
                                            () => _isButtonPressed = false),
                                        child: AnimatedScale(
                                          scale: _isButtonPressed ? 0.96 : 1.0,
                                          duration:
                                              const Duration(milliseconds: 100),
                                          curve: Curves.easeInOut,
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 100),
                                            width: double.infinity,
                                            height: 56,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  categoryColor,
                                                  categoryColor.withValues(
                                                    red: (categoryColor.r * 0.8)
                                                        .clamp(0, 1),
                                                    green:
                                                        (categoryColor.g * 0.8)
                                                            .clamp(0, 1),
                                                    blue:
                                                        (categoryColor.b * 0.8)
                                                            .clamp(0, 1),
                                                  ),
                                                ],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(18),
                                              boxShadow: [
                                                BoxShadow(
                                                  color:
                                                      categoryColor.withValues(
                                                          alpha:
                                                              _isButtonPressed
                                                                  ? 0.25
                                                                  : 0.15),
                                                  blurRadius: _isButtonPressed
                                                      ? 16
                                                      : 12,
                                                  offset: Offset(0,
                                                      _isButtonPressed ? 8 : 6),
                                                ),
                                              ],
                                            ),
                                            child: const Center(
                                              child: Text(
                                                'Got it',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.w600,
                                                  letterSpacing: 0.3,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Custom painter for shimmer border effect
class ShimmerBorderPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double borderRadius;

  ShimmerBorderPainter({
    required this.progress,
    required this.color,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const shimmerLength = 80.0;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    // Shimmer 1: Top edge (left to right)
    final topProgress = (progress * size.width).clamp(0.0, size.width);
    if (topProgress > 0) {
      final start = (topProgress - shimmerLength / 2).clamp(0.0, size.width);
      final end = (topProgress + shimmerLength / 2).clamp(0.0, size.width);

      paint.shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          color.withValues(alpha: 0.0),
          color.withValues(alpha: 0.8),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(start, 0, end - start, 1));

      canvas.drawLine(Offset(start, 0), Offset(end, 0), paint);
    }

    // Shimmer 2: Left edge (top to bottom)
    final leftProgress = (progress * size.height).clamp(0.0, size.height);
    if (leftProgress > 0) {
      final start = (leftProgress - shimmerLength / 2).clamp(0.0, size.height);
      final end = (leftProgress + shimmerLength / 2).clamp(0.0, size.height);

      paint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.0),
          color.withValues(alpha: 0.8),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, start, 1, end - start));

      canvas.drawLine(Offset(0, start), Offset(0, end), paint);
    }
  }

  @override
  bool shouldRepaint(ShimmerBorderPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
