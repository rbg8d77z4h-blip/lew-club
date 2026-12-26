import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 全屏渐变背景 + 彩色光斑，为玻璃模糊提供透出内容。
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.bgTop, AppColors.bg],
        ),
      ),
      child: Stack(
        children: const [
          Positioned(
            top: -90,
            left: -70,
            child: _Blob(color: AppColors.accent, size: 240, opacity: 0.32),
          ),
          Positioned(
            top: 140,
            right: -90,
            child: _Blob(color: AppColors.accentAlt, size: 280, opacity: 0.26),
          ),
          Positioned(
            bottom: -120,
            left: -50,
            child: _Blob(color: Color(0xFF2B3A67), size: 320, opacity: 0.30),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({
    required this.color,
    required this.size,
    required this.opacity,
  });

  final Color color;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: opacity), color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

/// 毛玻璃面板：背景模糊 + 半透明白色渐变 + 细亮边。
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.blur = 18,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.onLongPress,
  });

  final Widget child;
  final double borderRadius;
  final double blur;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final panel = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.13),
                Colors.white.withValues(alpha: 0.04),
              ],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: child,
        ),
      ),
    );

    if (onTap == null && onLongPress == null) return panel;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      child: panel,
    );
  }
}
