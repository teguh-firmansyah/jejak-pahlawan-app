import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/constants/app_colors.dart';

class GalatView extends StatelessWidget {
  const GalatView({super.key, required this.pesan, required this.onUlang});

  final String pesan;
  final VoidCallback onUlang;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: AppColors.primary),
            const SizedBox(height: 12),
            Text(pesan, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onUlang, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }
}
