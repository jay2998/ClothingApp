import 'package:flutter/material.dart';
import '../../core/constants/app_radius.dart';
import 'app_button.dart';

/// Backwards-compatible wrapper over [PrimaryButton] / [SecondaryButton].
///
/// Kept so the existing call sites keep compiling and behaving identically.
/// Prefer [PrimaryButton] and [SecondaryButton] in new code.
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final Color? backgroundColor;
  final Color? textColor;
  final Widget? icon;
  final double height;
  final double borderRadius;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.backgroundColor,
    this.textColor,
    this.icon,
    this.height = 52,
    this.borderRadius = AppRadius.md,
  });

  @override
  Widget build(BuildContext context) {
    if (isOutlined) {
      return SecondaryButton(
        text: text,
        onPressed: onPressed,
        isLoading: isLoading,
        icon: icon,
        height: height,
        borderRadius: borderRadius,
        textColor: textColor,
      );
    }

    return PrimaryButton(
      text: text,
      onPressed: onPressed,
      isLoading: isLoading,
      icon: icon,
      height: height,
      borderRadius: borderRadius,
      backgroundColor: backgroundColor,
      textColor: textColor,
    );
  }
}
