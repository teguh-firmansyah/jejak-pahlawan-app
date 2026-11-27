import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/models/app_user.dart';
import 'package:jejak_pahlawan/models/pahlawan.dart';
import 'package:jejak_pahlawan/screens/detail_pahlawan_page.dart';
import 'package:jejak_pahlawan/screens/login_page.dart';
import 'package:jejak_pahlawan/screens/main_page.dart';
import 'package:jejak_pahlawan/screens/register_page.dart';
import 'package:jejak_pahlawan/screens/splash_page.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String main = '/main';
  static const String detail = '/detail';
}

class AppRouting {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _buat(settings, const SplashPage());
      case AppRoutes.login:
        return _buat(settings, const LoginPage());
      case AppRoutes.register:
        return _buat(settings, const RegisterPage());
      case AppRoutes.main:
        final user = settings.arguments;
        if (user is AppUser) {
          return _buat(settings, MainPage(user: user));
        }
        return _tidakDitemukan(settings);
      case AppRoutes.detail:
        final pahlawan = settings.arguments;
        if (pahlawan is Pahlawan) {
          return _buat(settings, DetailPahlawanPage(pahlawan: pahlawan));
        }
        return _tidakDitemukan(settings);
      default:
        return _tidakDitemukan(settings);
    }
  }

  static Route<dynamic> _buat(RouteSettings settings, Widget halaman) {
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => halaman,
    );
  }

  static Route<dynamic> _tidakDitemukan(RouteSettings settings) {
    return _buat(
      settings,
      Scaffold(
        appBar: AppBar(title: const Text('Jejak Pahlawan')),
        body: const Center(child: Text('Halaman tidak ditemukan.')),
      ),
    );
  }
}
