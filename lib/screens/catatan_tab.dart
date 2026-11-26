import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/core/app_theme.dart';
import 'package:jejak_pahlawan/models/era.dart';
import 'package:jejak_pahlawan/models/hero_note.dart';
import 'package:jejak_pahlawan/services/api_exception.dart';
import 'package:jejak_pahlawan/services/era_service.dart';
import 'package:jejak_pahlawan/services/hero_note_service.dart';
import 'package:jejak_pahlawan/widgets/form_catatan_dialog.dart';
import 'package:jejak_pahlawan/widgets/galat_view.dart';
import 'package:jejak_pahlawan/widgets/konfirmasi_dialog.dart';

class _Data {
  const _Data(this.eras, this.notes);

  final List<Era> eras;
  final List<HeroNote> notes;
}

class CatatanTab extends StatefulWidget {
  const CatatanTab({super.key, required this.versi, required this.onBerubah});

  final int versi;
  final VoidCallback onBerubah;

  @override
  State<CatatanTab> createState() => _CatatanTabState();
}

class _CatatanTabState extends State<CatatanTab> {
  int? _eraFilter;
  List<Era> _eras = [];
  late Future<_Data> _future = _muat();

  Future<_Data> _muat() async {
    final service = HeroNoteService();
    final eras = await EraService().getAll();
    var notes = await service.getAll(eraId: _eraFilter);

    // Kalau era yang difilter sudah tidak ada, kembali ke "Semua era".
    if (_eraFilter != null && !eras.any((e) => e.id == _eraFilter)) {
      _eraFilter = null;
      notes = await service.getAll();
    }
    _eras = eras;
    return _Data(eras, notes);
  }

  @override
  void didUpdateWidget(covariant CatatanTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.versi != widget.versi) {
      _future = _muat();
    }
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  String _nilai(String s) => s.isEmpty ? '-' : s;

  Future<void> _tambah() async {
    if (_eras.isEmpty) {
      _pesan('Buat era dulu di tab Era.');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => FormCatatanDialog(eras: _eras, eraAwal: _eraFilter),
    );
    if (ok == true && mounted) {
      _pesan('Catatan berhasil ditambahkan.');
      widget.onBerubah();
    }
  }

  Future<void> _ubah(HeroNote n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => FormCatatanDialog(eras: _eras, catatan: n),
    );
    if (ok == true && mounted) {
      _pesan('Catatan berhasil diperbarui.');
      widget.onBerubah();
    }
  }

  Future<void> _hapus(HeroNote n) async {
    final yakin = await konfirmasiHapus(
      context,
      judul: 'Hapus catatan',
      isi: 'Hapus catatan "${n.name}"?',
    );
    if (!yakin || !mounted) return;

    try {
      await HeroNoteService().delete(n.id);
      if (!mounted) return;
      _pesan('Catatan berhasil dihapus.');
      widget.onBerubah();
    } on ApiException catch (e) {
      if (!mounted) return;
      _pesan(e.message);
    } catch (_) {
      if (!mounted) return;
      _pesan('Terjadi kesalahan yang tidak terduga.');
    }
  }

  void _lihat(HeroNote n) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(n.name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Era: ${n.eraName}'),
              const SizedBox(height: 8),
              Text('Tahun lahir: ${_nilai(n.birthYear)}'),
              Text('Tahun wafat: ${_nilai(n.deathYear)}'),
              Text('Tahun penetapan: ${_nilai(n.ascensionYear)}'),
              const SizedBox(height: 12),
              const Text(
                'Ringkasan jasa',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(n.summary.isEmpty ? 'Belum ada ringkasan.' : n.summary),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_Data>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.done && snap.hasError) {
          final e = snap.error;
          return GalatView(
            pesan: e is ApiException ? e.message : 'Gagal memuat catatan.',
            onUlang: () => setState(() => _future = _muat()),
          );
        }
        if (!snap.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final data = snap.data!;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  DropdownButtonFormField<int?>(
                    key: ValueKey(_eraFilter),
                    isExpanded: true,
                    initialValue: _eraFilter,
                    decoration: const InputDecoration(
                      labelText: 'Filter era',
                      prefixIcon: Icon(Icons.filter_list),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('Semua era'),
                      ),
                      ...data.eras.map(
                        (e) => DropdownMenuItem<int?>(
                          value: e.id,
                          child: Text(e.name, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ],
                    onChanged: (v) {
                      setState(() {
                        _eraFilter = v;
                        _future = _muat();
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: _tambah,
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah Catatan'),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: _daftar(data.notes)),
          ],
        );
      },
    );
  }

  Widget _daftar(List<HeroNote> notes) {
    if (notes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _eraFilter == null
                ? 'Belum ada catatan. Simpan pahlawan dari tab Explore atau tekan "Tambah Catatan".'
                : 'Belum ada catatan di era ini.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 12),
      itemCount: notes.length,
      itemBuilder: (context, i) {
        final n = notes[i];
        return Card(
          color: Colors.white,
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            onTap: () => _lihat(n),
            isThreeLine: true,
            title: Text(
              n.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Era: ${n.eraName}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text('${_nilai(n.birthYear)} – ${_nilai(n.deathYear)}'),
                if (n.summary.isNotEmpty)
                  Text(n.summary, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'ubah') {
                  _ubah(n);
                } else {
                  _hapus(n);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'ubah', child: Text('Ubah')),
                PopupMenuItem(value: 'hapus', child: Text('Hapus')),
              ],
            ),
          ),
        );
      },
    );
  }
}
