import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/core/app_theme.dart';
import 'package:jejak_pahlawan/models/app_user.dart';
import 'package:jejak_pahlawan/screens/login_page.dart';
import 'package:jejak_pahlawan/services/auth_service.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key, required this.user});

  final AppUser user;

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  bool _loading = false;

  Future<void> _keluar() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    setState(() => _loading = true);
    await AuthService().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final nama = widget.user.name;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.primary,
              child: Text(
                nama.isEmpty ? '?' : nama[0].toUpperCase(),
                style: const TextStyle(fontSize: 32, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            nama,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(widget.user.email, textAlign: TextAlign.center),
          const SizedBox(height: 32),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _loading ? null : _keluar,
              icon: const Icon(Icons.logout),
              label: Text(_loading ? 'Memproses...' : 'Keluar'),
            ),
          ),
        ],
      ),
    );
  }
}
