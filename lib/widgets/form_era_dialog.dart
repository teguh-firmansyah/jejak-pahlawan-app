import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/models/era.dart';
import 'package:jejak_pahlawan/services/api_exception.dart';
import 'package:jejak_pahlawan/services/crud_service.dart';
import 'package:jejak_pahlawan/widgets/app_text_field.dart';

class FormEraDialog extends StatefulWidget {
  const FormEraDialog({super.key, this.era});

  final Era? era;

  @override
  State<FormEraDialog> createState() => _FormEraDialogState();
}

class _FormEraDialogState extends State<FormEraDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.era?.name ?? '');
  late final _description = TextEditingController(
    text: widget.era?.description ?? '',
  );
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final service = CrudService();
      final era = widget.era;
      if (era == null) {
        await service.createEra(
          name: _name.text.trim(),
          description: _description.text.trim(),
        );
      } else {
        await service.updateEra(
          id: era.id,
          name: _name.text.trim(),
          description: _description.text.trim(),
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = (e.statusCode == 422 && e.message.contains('taken'))
            ? 'Nama era sudah dipakai.'
            : e.message;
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
      title: Text(widget.era == null ? 'Tambah Era' : 'Ubah Era'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  controller: _name,
                  label: 'Nama era',
                  enabled: !_loading,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    final teks = (v ?? '').trim();
                    if (teks.isEmpty) return 'Nama era wajib diisi.';
                    if (teks.length > 255) {
                      return 'Nama era maksimal 255 karakter.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _description,
                  label: 'Deskripsi (opsional)',
                  maxLines: 3,
                  enabled: !_loading,
                  validator: (v) => (v ?? '').trim().length > 1000
                      ? 'Deskripsi maksimal 1000 karakter.'
                      : null,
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
