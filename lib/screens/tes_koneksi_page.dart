import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jejak_pahlawan/core/api_constant.dart';

class TesKoneksiPage extends StatefulWidget {
  const TesKoneksiPage({super.key});

  @override
  State<TesKoneksiPage> createState() => _TesKoneksiPageState();
}

class _TesKoneksiPageState extends State<TesKoneksiPage> {
  late final Future<String> _pahlawan = _tesPahlawan();
  late final Future<String> _laravel = _tesLaravel();

  Future<String> _tesPahlawan() async {
    final res = await http.get(Uri.parse(ApiConstant.heroesUrl));
    final list = jsonDecode(res.body) as List;
    return 'Berhasil: ${list.length} pahlawan (status ${res.statusCode})';
  }

  Future<String> _tesLaravel() async {
    final res = await http.get(
      Uri.parse('${ApiConstant.baseUrl}/user'),
      headers: {'Accept': 'application/json'},
    );
    return 'Laravel terjangkau (status ${res.statusCode}; 401 itu normal karena belum login)';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jejak Pahlawan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Image.asset(
              'images/pahlawan1.jpeg',
              height: 100,
              errorBuilder: (_, __, ___) => const Text('Logo tidak ditemukan'),
            ),
          ),
          const SizedBox(height: 16),
          _HasilTes(judul: 'API pahlawan (Vercel)', hasil: _pahlawan),
          const SizedBox(height: 12),
          _HasilTes(judul: 'API Laravel', hasil: _laravel),
        ],
      ),
    );
  }
}

class _HasilTes extends StatelessWidget {
  const _HasilTes({required this.judul, required this.hasil});

  final String judul;
  final Future<String> hasil;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: FutureBuilder<String>(
          future: hasil,
          builder: (context, snap) {
            String teks;
            if (snap.connectionState != ConnectionState.done) {
              teks = 'Memuat...';
            } else if (snap.hasError) {
              teks = 'GAGAL: ${snap.error}';
            } else {
              teks = snap.data!;
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(teks),
              ],
            );
          },
        ),
      ),
    );
  }
}
