import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/core/app_theme.dart';
import 'package:jejak_pahlawan/models/era.dart';
import 'package:jejak_pahlawan/models/pahlawan.dart';
import 'package:jejak_pahlawan/services/api_exception.dart';
import 'package:jejak_pahlawan/services/era_service.dart';
import 'package:jejak_pahlawan/services/hero_note_service.dart';

class DetailPahlawanPage extends StatefulWidget {
  const DetailPahlawanPage({super.key, required this.pahlawan});

  final Pahlawan pahlawan;

  @override
  State<DetailPahlawanPage> createState() => _DetailPahlawanPageState();
}

class _DetailPahlawanPageState extends State<DetailPahlawanPage> {
  bool _menyimpan = false;

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _simpan() async {
    final p = widget.pahlawan;
    final era = await showDialog<Era>(
      context: context,
      builder: (_) => const _PilihEraDialog(),
    );
    if (era == null || !mounted) return;

    setState(() => _menyimpan = true);
    try {
      final service = HeroNoteService();

      final sudahAda = await service.getAll(eraId: era.id);
      final kembar = sudahAda.any(
        (n) => n.name.toLowerCase() == p.name.toLowerCase(),
      );
      if (kembar) {
        if (!mounted) return;
        setState(() => _menyimpan = false);
        _pesan('${p.name} sudah ada di era ${era.name}.');
        return;
      }

      await service.create(
        eraId: era.id,
        name: p.name,
        birthYear: p.birthYear,
        deathYear: p.deathYear,
        ascensionYear: p.ascensionYear,
        summary: p.description,
      );
      if (!mounted) return;
      Navigator.of(context).pop(era.name);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      _pesan(e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      _pesan('Terjadi kesalahan yang tidak terduga.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pahlawan;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pahlawan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.primary,
              child: Text(
                p.name.isEmpty ? '?' : p.name[0].toUpperCase(),
                style: const TextStyle(fontSize: 32, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            p.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  _Baris('Tahun lahir', p.birthYearTampil),
                  const Divider(height: 1),
                  _Baris('Tahun wafat', p.deathYearTampil),
                  const Divider(height: 1),
                  _Baris('Tahun penetapan', p.ascensionYearTampil),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Deskripsi',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(p.descriptionTampil),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _menyimpan ? null : _simpan,
              icon: const Icon(Icons.bookmark_add_outlined),
              label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan ke Koleksi'),
            ),
          ),
        ),
      ),
    );
  }
}

class _Baris extends StatelessWidget {
  const _Baris(this.label, this.nilai);

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(flex: 3, child: Text(nilai)),
        ],
      ),
    );
  }
}

class _PilihEraDialog extends StatefulWidget {
  const _PilihEraDialog();

  @override
  State<_PilihEraDialog> createState() => _PilihEraDialogState();
}

class _PilihEraDialogState extends State<_PilihEraDialog> {
  late final Future<List<Era>> _future = EraService().getAll();
  Era? _terpilih;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Simpan ke Koleksi'),
      content: SizedBox(
        width: double.maxFinite,
        child: FutureBuilder<List<Era>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 60,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snap.hasError) {
              final e = snap.error;
              return Text(
                e is ApiException ? e.message : 'Gagal memuat daftar era.',
              );
            }
            final eras = snap.data!;
            if (eras.isEmpty) {
              return const Text('Belum ada era. Buat era dulu di tab Koleksi.');
            }
            return DropdownButtonFormField<Era>(
              isExpanded: true,
              initialValue: _terpilih,
              decoration: const InputDecoration(
                labelText: 'Pilih era',
                border: OutlineInputBorder(),
              ),
              items: eras
                  .map(
                    (e) => DropdownMenuItem<Era>(
                      value: e,
                      child: Text(e.name, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (e) => setState(() => _terpilih = e),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: _terpilih == null
              ? null
              : () => Navigator.of(context).pop(_terpilih),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
