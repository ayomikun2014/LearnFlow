import 'package:flutter/material.dart';
import 'package:learnflow/constants/app_colors.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

// Reusable button we share across onboarding, login, and register screens
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Widget? loadingIndicator;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double width;
  final double height;
  final double borderRadius;
  final IconData? icon;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.loadingIndicator,
    this.backgroundColor,
    this.foregroundColor,
    this.width = double.infinity,
    this.height = 54,
    this.borderRadius = 16,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    // Fall back to our default brand colors if no custom color was passed in
    final bgColor = backgroundColor ?? AppColors.primary;
    final fgColor = foregroundColor ?? AppColors.white;

    // SizedBox controls the button width and height cleanly
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        // Disable taps while loading so the user doesn't double-submit
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          disabledBackgroundColor: bgColor.withValues(alpha: 0.75),
          disabledForegroundColor: fgColor.withValues(alpha: 0.7),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        // Show a spinner when loading, otherwise show the button text (and optional icon)
        child: isLoading
            ? (loadingIndicator ??
                  LoadingAnimationWidget.staggeredDotsWave(
                    color: fgColor,
                    size: 28,
                  ))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    text,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: 8),
                    Icon(icon, size: 20),
                  ],
                ],
              ),
      ),
    );
  }
}
