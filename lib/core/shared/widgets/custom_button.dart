import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double height;
  final double borderRadius;
  final double elevation;
  final EdgeInsets padding;
  final Widget? icon;
  final IconPosition iconPosition;
  final double fontSize;
  final FontWeight fontWeight;
  final Gradient? gradient;
  final BorderSide? borderSide;
  final List<BoxShadow>? boxShadow;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height = 48,
    this.borderRadius = 12,
    this.elevation = 2,
    this.padding = const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
    this.icon,
    this.iconPosition = IconPosition.left,
    this.fontSize = 16,
    this.fontWeight = FontWeight.bold,
    this.gradient,
    this.borderSide,
    this.boxShadow,
  });

  bool get _isInteractive => !isLoading && isEnabled && onPressed != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBgColor = backgroundColor ?? theme.primaryColor;
    final effectiveTextColor = textColor ?? Colors.white;

    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: _isInteractive ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: effectiveTextColor,
          disabledForegroundColor: effectiveTextColor.withOpacity(0.6),
          elevation: 0,
          padding: padding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            side: borderSide ?? BorderSide.none,
          ),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient:
                gradient ??
                (_isInteractive
                    ? LinearGradient(
                        colors: [effectiveBgColor, effectiveBgColor.darken(10)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null),
            color: gradient == null
                ? (isEnabled && !isLoading
                      ? effectiveBgColor
                      : effectiveBgColor.withOpacity(0.6))
                : null,
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow:
                boxShadow ??
                (_isInteractive
                    ? [
                        BoxShadow(
                          color: effectiveBgColor.withOpacity(0.3),
                          blurRadius: elevation * 2,
                          offset: Offset(0, elevation),
                        ),
                      ]
                    : null),
          ),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            child: isLoading
                ? SizedBox(
                    height: height * 0.5,
                    width: height * 0.5,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        effectiveTextColor,
                      ),
                    ),
                  )
                : _buildButtonContent(effectiveTextColor),
          ),
        ),
      ),
    );
  }

  Widget _buildButtonContent(Color textColor) {
    if (icon == null) {
      return Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: textColor,
        ),
        textAlign: TextAlign.center,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (iconPosition == IconPosition.left) icon!,
        if (iconPosition == IconPosition.left && text.isNotEmpty)
          const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: fontWeight,
              color: textColor,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (iconPosition == IconPosition.right && text.isNotEmpty)
          const SizedBox(width: 8),
        if (iconPosition == IconPosition.right) icon!,
      ],
    );
  }
}

enum IconPosition { left, right }

// Extension for darkening colors
extension ColorExtension on Color {
  Color darken(int percent) {
    assert(percent >= 0 && percent <= 100);
    final factor = 1 - (percent / 100);
    return Color.fromRGBO(
      (red * factor).round().clamp(0, 255),
      (green * factor).round().clamp(0, 255),
      (blue * factor).round().clamp(0, 255),
      opacity,
    );
  }

  Color lighten(int percent) {
    assert(percent >= 0 && percent <= 100);
    final factor = 1 + (percent / 100);
    return Color.fromRGBO(
      (red * factor).round().clamp(0, 255),
      (green * factor).round().clamp(0, 255),
      (blue * factor).round().clamp(0, 255),
      opacity,
    );
  }
}

class CustomIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? iconColor;
  final double size;
  final double iconSize;
  final bool isLoading;

  const CustomIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.backgroundColor,
    this.iconColor,
    this.size = 48,
    this.iconSize = 24,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? Theme.of(context).primaryColor,
          foregroundColor: iconColor ?? Colors.white,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(size / 2),
          ),
          elevation: 2,
        ),
        child: isLoading
            ? SizedBox(
                height: iconSize * 0.8,
                width: iconSize * 0.8,
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon, size: iconSize),
      ),
    );
  }
}

class CustomTextButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? textColor;
  final double fontSize;
  final FontWeight fontWeight;
  final bool isLoading;

  const CustomTextButton({
    super.key,
    required this.text,
    this.onPressed,
    this.textColor,
    this.fontSize = 14,
    this.fontWeight = FontWeight.w500,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: isLoading ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: textColor ?? Theme.of(context).primaryColor,
      ),
      child: isLoading
          ? SizedBox(
              height: 16,
              width: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  textColor ?? Theme.of(context).primaryColor,
                ),
              ),
            )
          : Text(
              text,
              style: TextStyle(fontSize: fontSize, fontWeight: fontWeight),
            ),
    );
  }
}
