import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/constants/app_colors.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.24);

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.05),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: radius,
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.19),
        child: Image.asset(
          'images/pahlawan1.jpeg',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            color: AppColors.primarySoft,
            alignment: Alignment.center,
            child: Icon(
              Icons.account_balance_rounded,
              size: size * 0.46,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
