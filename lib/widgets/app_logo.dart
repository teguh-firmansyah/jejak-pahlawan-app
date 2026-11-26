import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/core/app_theme.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'images/pahlawan1.jpeg',
      height: size,
      errorBuilder: (_, _, _) =>
          Icon(Icons.flag, size: size, color: AppColors.primary),
    );
  }
}
