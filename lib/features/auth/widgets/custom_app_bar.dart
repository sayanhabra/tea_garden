import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Color? titleColor;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final List<Widget>? actions;
  final bool centerTitle;
  final double elevation;
  final Color? backgroundColor;
  final Gradient? gradient;
  final Widget? leading;
  final Widget? titleWidget;
  final double titleFontSize;
  final FontWeight titleFontWeight;
  final bool showShadow;
  final ShapeBorder? shape;
  final PreferredSizeWidget? bottom;
  final bool automaticallyImplyLeading;

  const CustomAppBar({
    super.key,
    required this.title,
    this.titleColor,
    this.showBackButton = false,
    this.onBackPressed,
    this.actions,
    this.centerTitle = true,
    this.elevation = 2,
    this.backgroundColor,
    this.gradient,
    this.leading,
    this.titleWidget,
    this.titleFontSize = 20,
    this.titleFontWeight = FontWeight.bold,
    this.showShadow = true,
    this.shape,
    this.bottom,
    this.automaticallyImplyLeading = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title:
          titleWidget ??
          Text(
            title,
            style: TextStyle(
              color: titleColor ?? Colors.white,
              fontWeight: titleFontWeight,
              fontSize: titleFontSize,
              letterSpacing: 0.5,
            ),
          ),
      centerTitle: centerTitle,
      elevation: showShadow ? elevation : 0,
      automaticallyImplyLeading: automaticallyImplyLeading,

      // Gradient or solid color background
      flexibleSpace: _buildFlexibleSpace(),

      backgroundColor: backgroundColor ?? Colors.transparent,

      iconTheme: IconThemeData(color: titleColor ?? Colors.white),
      actionsIconTheme: IconThemeData(color: titleColor ?? Colors.white),

      leading: leading ?? (showBackButton ? _buildBackButton(context) : null),
      actions: actions,
      shape: shape,
      bottom: bottom,
    );
  }

  Widget _buildFlexibleSpace() {
    if (gradient != null) {
      return Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: shape is RoundedRectangleBorder
              ? (shape as RoundedRectangleBorder).borderRadius
              : BorderRadius.zero,
        ),
      );
    } else if (backgroundColor != null) {
      return Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: shape is RoundedRectangleBorder
              ? (shape as RoundedRectangleBorder).borderRadius
              : BorderRadius.zero,
        ),
      );
    } else {
      return Container(
        decoration: BoxDecoration(
          gradient: _getDefaultGradient(),
          borderRadius: shape is RoundedRectangleBorder
              ? (shape as RoundedRectangleBorder).borderRadius
              : BorderRadius.zero,
        ),
      );
    }
  }

  Widget _buildBackButton(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_ios, size: 20),
      onPressed: onBackPressed ?? () => Navigator.pop(context),
      splashRadius: 24,
    );
  }

  Gradient _getDefaultGradient() {
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF84B432), // Original green
        Color(0xFF6B8E23), // Darker olive green
        Color(0xFF9ACD32), // Yellow green
      ],
      stops: [0.0, 0.5, 1.0],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
    bottom != null
        ? kToolbarHeight + bottom!.preferredSize.height
        : kToolbarHeight,
  );
}

// Extension for additional gradient app bar styles
class GradientAppBarStyles {
  // Green gradient (original style)
  static const Gradient greenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF84B432), Color(0xFF6B8E23)],
  );

  // Material Green gradient
  static const Gradient materialGreenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2E7D32), Color(0xFF1B5E20), Color(0xFF0D47A1)],
  );

  // Dark Green gradient
  static const Gradient darkGreenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF004D40), Color(0xFF00695C), Color(0xFF00897B)],
  );

  // Forest Green gradient
  static const Gradient forestGreenGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF228B22), Color(0xFF006400), Color(0xFF228B22)],
  );

  // Tea Garden gradient (inspired by tea leaves)
  static const Gradient teaGardenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF558B2F),
      Color(0xFF33691E),
      Color(0xFF1B5E20),
      Color(0xFF558B2F),
    ],
    stops: [0.0, 0.3, 0.7, 1.0],
  );

  // Golden gradient (for premium/featured screens)
  static const Gradient goldenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD700), Color(0xFFFFA000), Color(0xFFFF8F00)],
  );

  // Blue gradient (for healthcare/medical screens)
  static const Gradient blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0288D1), Color(0xFF01579B), Color(0xFF0277BD)],
  );

  // Purple gradient (for premium features)
  static const Gradient purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7B1FA2), Color(0xFF9C27B0), Color(0xFFE040FB)],
  );

  // Orange gradient (for warning/important features)
  static const Gradient orangeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF57C00), Color(0xFFE65100), Color(0xFFFF9800)],
  );

  // Metallic gradient
  static const Gradient metallicGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFBDBDBD), Color(0xFF9E9E9E), Color(0xFF757575)],
  );

  // Radial gradient for special effects
  static Gradient getRadialGradient(Color color) {
    return RadialGradient(
      center: Alignment.topRight,
      radius: 1.5,
      colors: [color, color.withOpacity(0.8), color.withOpacity(0.6)],
      stops: const [0.0, 0.5, 1.0],
    );
  }

  // Diagonal gradient with custom colors
  static Gradient getCustomDiagonalGradient({
    required Color startColor,
    required Color endColor,
    Alignment begin = Alignment.topLeft,
    Alignment end = Alignment.bottomRight,
  }) {
    return LinearGradient(
      begin: begin,
      end: end,
      colors: [startColor, endColor],
    );
  }

  // Animated gradient (for static use, colors will be fixed)
  static const Gradient animatedGreenGradient = LinearGradient(
    begin: Alignment(-1.0, -1.0),
    end: Alignment(1.0, 1.0),
    colors: [
      Color(0xFF84B432),
      Color(0xFF6B8E23),
      Color(0xFF9ACD32),
      Color(0xFF84B432),
    ],
    stops: [0.0, 0.3, 0.6, 1.0],
  );
}

// Optional: Animated Gradient App Bar for dynamic effects
class AnimatedGradientAppBar extends StatefulWidget {
  final String title;
  final Color? titleColor;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final List<Widget>? actions;
  final bool centerTitle;
  final List<Color> colors;
  final Duration animationDuration;

  const AnimatedGradientAppBar({
    super.key,
    required this.title,
    this.titleColor,
    this.showBackButton = false,
    this.onBackPressed,
    this.actions,
    this.centerTitle = true,
    this.colors = const [Color(0xFF84B432), Color(0xFF6B8E23)],
    this.animationDuration = const Duration(seconds: 3),
  });

  @override
  State<AnimatedGradientAppBar> createState() => _AnimatedGradientAppBarState();
}

class _AnimatedGradientAppBarState extends State<AnimatedGradientAppBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Alignment> _alignmentAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    )..repeat(reverse: true);

    _alignmentAnimation = TweenSequence<Alignment>([
      TweenSequenceItem(
        tween: Tween<Alignment>(
          begin: Alignment.topLeft,
          end: Alignment.centerRight,
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<Alignment>(
          begin: Alignment.centerRight,
          end: Alignment.bottomLeft,
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<Alignment>(
          begin: Alignment.bottomLeft,
          end: Alignment.topLeft,
        ),
        weight: 1,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _alignmentAnimation,
      builder: (context, child) {
        return CustomAppBar(
          title: widget.title,
          titleColor: widget.titleColor,
          showBackButton: widget.showBackButton,
          onBackPressed: widget.onBackPressed,
          actions: widget.actions,
          centerTitle: widget.centerTitle,
          gradient: LinearGradient(
            begin: _alignmentAnimation.value,
            end: Alignment(
              -_alignmentAnimation.value.x,
              -_alignmentAnimation.value.y,
            ),
            colors: widget.colors,
          ),
        );
      },
    );
  }
}
