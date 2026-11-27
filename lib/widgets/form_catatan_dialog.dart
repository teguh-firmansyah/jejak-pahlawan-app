import 'package:flutter/material.dart';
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
      (v ?? '').trim().length > batas
      ? '$nama maksimal $batas karakter.'
      : null;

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
    return AlertDialog(
      title: Text(widget.catatan == null ? 'Tambah Catatan' : 'Ubah Catatan'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: _eraId,
                  decoration: const InputDecoration(
                    labelText: 'Era',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(),
                  ),
                  items: widget.eras
                      .map(
                        (e) => DropdownMenuItem<int>(
                          value: e.id,
                          child: Text(e.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: _loading
                      ? null
                      : (v) => setState(() => _eraId = v),
                  validator: (v) => v == null ? 'Era wajib dipilih.' : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _name,
                  label: 'Nama pahlawan',
                  enabled: !_loading,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    final teks = (v ?? '').trim();
                    if (teks.isEmpty) return 'Nama pahlawan wajib diisi.';
                    if (teks.length > 255) {
                      return 'Nama pahlawan maksimal 255 karakter.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _lahir,
                  label: 'Tahun lahir (boleh teks)',
                  enabled: !_loading,
                  textInputAction: TextInputAction.next,
                  validator: (v) => _maks(v, 50, 'Tahun lahir'),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _wafat,
                  label: 'Tahun wafat (boleh teks)',
                  enabled: !_loading,
                  textInputAction: TextInputAction.next,
                  validator: (v) => _maks(v, 50, 'Tahun wafat'),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _penetapan,
                  label: 'Tahun penetapan (boleh teks)',
                  enabled: !_loading,
                  textInputAction: TextInputAction.next,
                  validator: (v) => _maks(v, 50, 'Tahun penetapan'),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _ringkasan,
                  label: 'Ringkasan jasa (opsional)',
                  maxLines: 4,
                  enabled: !_loading,
                  validator: (v) => _maks(v, 2000, 'Ringkasan'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      _error!,
                      style: TextStyle(color: Colors.red.shade900),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _loading ? null : _simpan,
          child: _loading
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}
