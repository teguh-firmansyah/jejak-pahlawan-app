import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/constants/app_colors.dart';
import 'package:jejak_pahlawan/routes/app_routing.dart';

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
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          onPrimary: Colors.white,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AppColors.cream,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
        ),
      ),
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
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRouting.onGenerateRoute,
      onGenerateInitialRoutes: (initialRoute) => [
        AppRouting.onGenerateRoute(const RouteSettings(name: AppRoutes.splash)),
      ],
    );
  }
}
