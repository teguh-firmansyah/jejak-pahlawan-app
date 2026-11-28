import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/constants/app_colors.dart';
import 'package:jejak_pahlawan/models/era.dart';
import 'package:jejak_pahlawan/models/hero_note.dart';
import 'package:jejak_pahlawan/services/api_exception.dart';
import 'package:jejak_pahlawan/services/crud_service.dart';
import 'package:jejak_pahlawan/widgets/app_text_field.dart';

class FormCatatanDialog extends StatefulWidget {
  const FormCatatanDialog({
    super.key,
    required this.eras,
    this.catatan,
    this.eraAwal,
  });

  final List<Era> eras;
  final HeroNote? catatan;
  final int? eraAwal;

  @override
  State<FormCatatanDialog> createState() => _FormCatatanDialogState();
}

class _FormCatatanDialogState extends State<FormCatatanDialog> {
  final _formKey = GlobalKey<FormState>();
  late int? _eraId = widget.catatan?.eraId ?? widget.eraAwal;
  late final _name = TextEditingController(text: widget.catatan?.name ?? '');
  late final _lahir = TextEditingController(
    text: widget.catatan?.birthYear ?? '',
  );
  late final _wafat = TextEditingController(
    text: widget.catatan?.deathYear ?? '',
  );
  late final _penetapan = TextEditingController(
    text: widget.catatan?.ascensionYear ?? '',
  );
  late final _ringkasan = TextEditingController(
    text: widget.catatan?.summary ?? '',
  );
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _lahir.dispose();
    _wafat.dispose();
    _penetapan.dispose();
    _ringkasan.dispose();
    super.dispose();
  }

  String? _maks(String? v, int batas, String nama) =>
      (v ?? '').trim().length > batas ? '$nama maksimal$batas karakter.' : null;

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final service = CrudService();
      final catatan = widget.catatan;
      if (catatan == null) {
        await service.createHeroNote(
          eraId: _eraId!,
          name: _name.text.trim(),
          birthYear: _lahir.text.trim(),
          deathYear: _wafat.text.trim(),
          ascensionYear: _penetapan.text.trim(),
          summary: _ringkasan.text.trim(),
        );
      } else {
        await service.updateHeroNote(
          id: catatan.id,
          eraId: _eraId!,
          name: _name.text.trim(),
          birthYear: _lahir.text.trim(),
          deathYear: _wafat.text.trim(),
          ascensionYear: _penetapan.text.trim(),
          summary: _ringkasan.text.trim(),
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Terjadi kesalahan yang tidak terduga.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.catatan != null;

    return Dialog(
      backgroundColor: AppColors.cream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEdit ? 'Ubah Catatan' : 'Tambah Catatan',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Text(
                          'Lengkapi data tokoh dan periode sejarah',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _loading
                        ? null
                        : () => Navigator.of(context).pop(false),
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<int>(
                        isExpanded: true,
                        initialValue: _eraId,
                        dropdownColor: AppColors.surface,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textSecondary,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Era',
                          prefixIcon: const Icon(
                            Icons.timeline_rounded,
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
                        items: widget.eras
                            .map(
                              (e) => DropdownMenuItem<int>(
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
                            )
                            .toList(),
                        onChanged: _loading
                            ? null
                            : (v) => setState(() => _eraId = v),
                        validator: (v) =>
                            v == null ? 'Era wajib dipilih.' : null,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _name,
                        label: 'Nama pahlawan',
                        icon: Icons.person_outline_rounded,
                        enabled: !_loading,
                        textInputAction: TextInputAction.next,
                        validator: (v) {
                          final teks = (v ?? '').trim();
                          if (teks.isEmpty) {
                            return 'Nama pahlawan wajib diisi.';
                          }
                          if (teks.length > 255) {
                            return 'Nama pahlawan maksimal 255 karakter.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: _lahir,
                              label: 'Tahun lahir',
                              helperText: 'Boleh teks',
                              icon: Icons.event_outlined,
                              enabled: !_loading,
                              textInputAction: TextInputAction.next,
                              validator: (v) => _maks(v, 50, 'Tahun lahir'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppTextField(
                              controller: _wafat,
                              label: 'Tahun wafat',
                              helperText: 'Boleh teks',
                              icon: Icons.event_busy_outlined,
                              enabled: !_loading,
                              textInputAction: TextInputAction.next,
                              validator: (v) => _maks(v, 50, 'Tahun wafat'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _penetapan,
                        label: 'Tahun penetapan',
                        helperText: 'Boleh teks',
                        icon: Icons.verified_outlined,
                        enabled: !_loading,
                        textInputAction: TextInputAction.next,
                        validator: (v) => _maks(v, 50, 'Tahun penetapan'),
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _ringkasan,
                        label: 'Ringkasan jasa (opsional)',
                        icon: Icons.notes_rounded,
                        maxLines: 4,
                        enabled: !_loading,
                        validator: (v) => _maks(v, 2000, 'Ringkasan'),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.errorBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.errorBorder),
                          ),
                          child: Text(
                            _error!,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.errorText,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 20, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _loading
                        ? null
                        : () => Navigator.of(context).pop(false),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _loading ? null : _simpan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _loading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Simpan',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
