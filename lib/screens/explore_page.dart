import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/core/app_theme.dart';
import 'package:jejak_pahlawan/models/pahlawan.dart';
import 'package:jejak_pahlawan/screens/detail_pahlawan_page.dart';
import 'package:jejak_pahlawan/services/api_exception.dart';
import 'package:jejak_pahlawan/services/hero_service.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, required this.onLihatKoleksi});
  final VoidCallback onLihatKoleksi;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  late Future<List<Pahlawan>> _future = HeroService().fetchAll();
  final _cari = TextEditingController();
  String _kata = '';

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  void _muatUlang() {
    setState(() {
      _future = HeroService().fetchAll();
    });
  }

  Future<void> _buka(Pahlawan p) async {
    final namaEra = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => DetailPahlawanPage(pahlawan: p)),
    );
    if (namaEra == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${p.name} disimpan ke era $namaEra.'),
          action: SnackBarAction(
            label: 'Lihat',
            onPressed: widget.onLihatKoleksi,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _cari,
              onChanged: (v) => setState(() => _kata = v),
              decoration: InputDecoration(
                hintText: 'Cari nama pahlawan',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _kata.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _cari.clear();
                          setState(() => _kata = '');
                        },
                      ),
                filled: true,
                fillColor: Colors.white,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Pahlawan>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (snap.hasError) {
                  final e = snap.error;
                  return _Galat(
                    pesan: e is ApiException
                        ? e.message
                        : 'Terjadi kesalahan saat memuat data.',
                    onUlang: _muatUlang,
                  );
                }
                return _daftar(snap.data!);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _daftar(List<Pahlawan> semua) {
    final kata = _kata.trim().toLowerCase();
    final hasil = kata.isEmpty
        ? semua
        : semua.where((p) => p.name.toLowerCase().contains(kata)).toList();

    if (hasil.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Tidak ada pahlawan dengan nama "${_kata.trim()}".',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('${hasil.length} pahlawan'),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: hasil.length,
            itemBuilder: (context, i) {
              final p = hasil[i];
              return Card(
                color: Colors.white,
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    child: Text(p.name.isEmpty ? '?' : p.name[0].toUpperCase()),
                  ),
                  title: Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text('${p.birthYearTampil} – ${p.deathYearTampil}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _buka(p),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Galat extends StatelessWidget {
  const _Galat({required this.pesan, required this.onUlang});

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
