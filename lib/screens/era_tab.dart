import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/constants/app_colors.dart';
import 'package:jejak_pahlawan/models/era.dart';
import 'package:jejak_pahlawan/services/api_exception.dart';
import 'package:jejak_pahlawan/services/crud_service.dart';
import 'package:jejak_pahlawan/widgets/form_era_dialog.dart';
import 'package:jejak_pahlawan/widgets/galat_view.dart';
import 'package:jejak_pahlawan/widgets/konfirmasi_dialog.dart';

class EraTab extends StatefulWidget {
  const EraTab({super.key, required this.versi, required this.onBerubah});

  final int versi;
  final VoidCallback onBerubah;

  @override
  State<EraTab> createState() => _EraTabState();
}

class _EraTabState extends State<EraTab> {
  late Future<List<Era>> _future = CrudService().getEras();

  @override
  void didUpdateWidget(covariant EraTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.versi != widget.versi) {
      _future = CrudService().getEras();
    }
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _tambah() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => const FormEraDialog(),
    );
    if (ok == true && mounted) {
      _pesan('Era berhasil ditambahkan.');
      widget.onBerubah();
    }
  }

  Future<void> _ubah(Era era) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => FormEraDialog(era: era),
    );
    if (ok == true && mounted) {
      _pesan('Era berhasil diperbarui.');
      widget.onBerubah();
    }
  }

  Future<void> _hapus(Era era) async {
    final yakin = await konfirmasiHapus(
      context,
      judul: 'Hapus era',
      isi: 'Hapus era "${era.name}"?',
    );
    if (!yakin || !mounted) return;

    try {
      await CrudService().deleteEra(era.id);
      if (!mounted) return;
      _pesan('Era berhasil dihapus.');
      widget.onBerubah();
    } on ApiException catch (e) {
      if (!mounted) return;
      _pesan(e.message);
    } catch (_) {
      if (!mounted) return;
      _pesan('Terjadi kesalahan yang tidak terduga.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: _tambah,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Era'),
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Era>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.done &&
                  snap.hasError) {
                final e = snap.error;
                return GalatView(
                  pesan: e is ApiException ? e.message : 'Gagal memuat era.',
                  onUlang: () =>
                      setState(() => _future = CrudService().getEras()),
                );
              }
              if (!snap.hasData) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              final eras = snap.data!;
              if (eras.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Belum ada era. Tekan "Tambah Era" untuk membuatnya.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 12),
                itemCount: eras.length,
                itemBuilder: (context, i) {
                  final era = eras[i];
                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    child: ListTile(
                      isThreeLine: era.description.isNotEmpty,
                      title: Text(
                        era.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (era.description.isNotEmpty)
                            Text(
                              era.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          const SizedBox(height: 4),
                          Text(
                            '${era.heroNotesCount} catatan',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'ubah') {
                            _ubah(era);
                          } else {
                            _hapus(era);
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
            },
          ),
        ),
      ],
    );
  }
}
