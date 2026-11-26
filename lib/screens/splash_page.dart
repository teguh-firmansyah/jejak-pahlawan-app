import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/core/app_theme.dart';
import 'package:jejak_pahlawan/models/app_user.dart';
import 'package:jejak_pahlawan/screens/login_page.dart';
import 'package:jejak_pahlawan/screens/main_page.dart';
import 'package:jejak_pahlawan/services/api_exception.dart';
import 'package:jejak_pahlawan/services/auth_service.dart';
import 'package:jejak_pahlawan/services/token_storage.dart';
import 'package:jejak_pahlawan/widgets/app_logo.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _mulai();
  }

  Future<void> _mulai() async {
    final userFuture = _cekUser(AuthService());
    await Future<void>.delayed(const Duration(seconds: 2));
    final user = await userFuture;

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => user == null ? const LoginPage() : MainPage(user: user),
      ),
    );
  }

  Future<AppUser?> _cekUser(AuthService auth) async {
    if (!await auth.sudahPunyaToken()) return null;
    try {
      return await auth.currentUser();
    } on ApiException catch (e) {
      if (e.statusCode == 401) await TokenStorage.clear();
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            AppLogo(size: 140),
            SizedBox(height: 16),
            Text(
              'Jejak Pahlawan',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
