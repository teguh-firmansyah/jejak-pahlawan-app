import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/services/api_exception.dart';
import 'package:jejak_pahlawan/services/auth_service.dart';
import 'package:jejak_pahlawan/services/era_service.dart';
import 'package:jejak_pahlawan/services/hero_note_service.dart';
import 'package:jejak_pahlawan/services/hero_service.dart';

const String _email = 'teguh@example.com';
const String _password = 'rahasia123';

class TesKoneksiPage extends StatefulWidget {
  const TesKoneksiPage({super.key});

  @override
  State<TesKoneksiPage> createState() => _TesKoneksiPageState();
}

class _TesKoneksiPageState extends State<TesKoneksiPage> {
  final List<String> _log = [];
  bool _berjalan = false;

  Future<void> _langkah(String nama, Future<String> Function() aksi) async {
    String hasil;
    try {
      hasil = await aksi();
    } on ApiException catch (e) {
      hasil = 'GAGAL: ${e.message}';
    } catch (e) {
      hasil = 'GAGAL: $e';
    }
    if (!mounted) return;
    setState(() => _log.add('$nama -> $hasil'));
  }

  Future<void> _jalankan() async {
    setState(() {
      _log.clear();
      _berjalan = true;
    });

    final auth = AuthService();

    await _langkah('Login', () async {
      final u = await auth.login(email: _email, password: _password);
      return 'OK: ${u.name} (${u.email})';
    });
    await _langkah('Ambil user dari token', () async {
      final u = await auth.currentUser();
      return 'OK: ${u.name}';
    });
    await _langkah('Daftar era', () async {
      final eras = await EraService().getAll();
      return 'OK: ${eras.length} era (${eras.map((e) => e.name).join(', ')})';
    });
    await _langkah('Daftar catatan pahlawan', () async {
      final notes = await HeroNoteService().getAll();
      return 'OK: ${notes.length} catatan';
    });
    await _langkah('Daftar pahlawan (public API)', () async {
      final list = await HeroService().fetchAll();
      final teks = list.firstWhere((p) => int.tryParse(p.birthYear) == null);
      return 'OK: ${list.length} pahlawan; tahun lahir teks: '
          '${teks.name} = "${teks.birthYear}"';
    });
    await _langkah('Logout', () async {
      await auth.logout();
      return 'OK';
    });
    await _langkah('Ambil user setelah logout (harus ditolak)', () async {
      try {
        await auth.currentUser();
        return 'SALAH: seharusnya ditolak';
      } on ApiException catch (e) {
        return 'OK, ditolak (${e.statusCode}): ${e.message}';
      }
    });

    if (mounted) setState(() => _berjalan = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jejak Pahlawan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ElevatedButton(
            onPressed: _berjalan ? null : _jalankan,
            child: Text(_berjalan ? 'Berjalan...' : 'Jalankan tes layanan'),
          ),
          const SizedBox(height: 12),
          ..._log.map(
            (baris) => Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(baris),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
