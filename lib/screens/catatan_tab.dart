import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/constants/app_colors.dart';
import 'package:jejak_pahlawan/models/era.dart';
import 'package:jejak_pahlawan/models/hero_note.dart';
import 'package:jejak_pahlawan/services/api_exception.dart';
import 'package:jejak_pahlawan/services/crud_service.dart';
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
    final service = CrudService();
    final eras = await CrudService().getEras();
    var notes = await service.getHeroNotes(eraId: _eraFilter);

    // Kalau era yang difilter sudah tidak ada, kembali ke "Semua era".
    if (_eraFilter != null && !eras.any((e) => e.id == _eraFilter)) {
      _eraFilter = null;
      notes = await service.getHeroNotes();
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
      await CrudService().deleteHeroNote(n.id);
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
      builder: (context) => Dialog(
        backgroundColor: AppColors.cream,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 14, 12),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.history_edu_rounded,
                        color: AppColors.primary,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        n.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.border),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Era: ${n.eraName}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            _InfoBaris(
                              label: 'Tahun lahir',
                              nilai: _nilai(n.birthYear),
                            ),
                            const Divider(height: 14, color: AppColors.border),
                            _InfoBaris(
                              label: 'Tahun wafat',
                              nilai: _nilai(n.deathYear),
                            ),
                            const Divider(height: 14, color: AppColors.border),
                            _InfoBaris(
                              label: 'Tahun penetapan',
                              nilai: _nilai(n.ascensionYear),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ringkasan jasa',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              n.summary.isEmpty
                                  ? 'Belum ada ringkasan.'
                                  : n.summary,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1, color: AppColors.border),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Tutup',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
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
            child: CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 2.6,
            ),
          );
        }

        final data = snap.data!;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Column(
                children: [
                  DropdownButtonFormField<int?>(
                    key: ValueKey(_eraFilter),
                    isExpanded: true,
                    initialValue: _eraFilter,
                    dropdownColor: AppColors.surface,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Filter era',
                      prefixIcon: const Icon(
                        Icons.filter_list_rounded,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.border,
                          width: 1.2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.8,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text(
                          'Semua era',
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      ...data.eras.map(
                        (e) => DropdownMenuItem<int?>(
                          value: e.id,
                          child: Text(
                            e.name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.textPrimary,
                            ),
                          ),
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
                  const SizedBox(height: 10),
                  SizedBox(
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
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 350),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.note_add_outlined,
                    size: 36,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Belum Ada Catatan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _eraFilter == null
                        ? 'Belum ada catatan. Simpan pahlawan dari tab Explore atau tekan "Tambah Catatan".'
                        : 'Belum ada catatan di era ini.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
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
      itemCount: notes.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final n = notes[i];
        return Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _lihat(n),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Era: ${n.eraName}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          n.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 13,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${_nilai(n.birthYear)} – ${_nilai(n.deathYear)}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        if (n.summary.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            n.summary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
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
                        _ubah(n);
                      } else {
                        _hapus(n);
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
                              style: TextStyle(color: AppColors.errorText),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _InfoBaris extends StatelessWidget {
  const _InfoBaris({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          nilai,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
