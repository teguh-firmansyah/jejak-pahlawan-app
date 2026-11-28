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
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Text(teks),
        ),
      );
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
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _tambah,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 20),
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
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                    strokeWidth: 2.6,
                  ),
                );
              }

              final eras = snap.data!;
              if (eras.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_stories_outlined,
                              size: 36,
                              color: AppColors.primary,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Belum Ada Era',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Belum ada era. Tekan "Tambah Era" untuk membuatnya.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                itemCount: eras.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final era = eras[i];
                  return Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.16),
                            ),
                          ),
                          child: const Icon(
                            Icons.bookmark_rounded,
                            size: 20,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                era.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              if (era.description.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  era.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${era.heroNotesCount} catatan',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          color: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(color: AppColors.border),
                          ),
                          icon: const Icon(
                            Icons.more_vert_rounded,
                            color: AppColors.textSecondary,
                          ),
                          onSelected: (v) {
                            if (v == 'ubah') {
                              _ubah(era);
                            } else {
                              _hapus(era);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'ubah',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                    color: AppColors.textPrimary,
                                  ),
                                  SizedBox(width: 10),
                                  Text('Ubah'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'hapus',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: AppColors.errorText,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Hapus',
                                    style: TextStyle(
                                      color: AppColors.errorText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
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
