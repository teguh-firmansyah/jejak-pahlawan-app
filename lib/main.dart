import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/core/app_theme.dart';
import 'package:jejak_pahlawan/screens/tes_koneksi_page.dart';

void main() {
  runApp(const JejakPahlawanApp());
}

class JejakPahlawanApp extends StatelessWidget {
  const JejakPahlawanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jejak Pahlawan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Membatasi lebar tampilan seperti layar HP (maks 480 px) dan menaruhnya di tengah.
      builder: (context, child) {
        return Container(
          color: AppColors.outerBackground,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: child!,
                ),
              ),
            ],
          ),
        );
      },
      home: const TesKoneksiPage(),
    );
  }
}
