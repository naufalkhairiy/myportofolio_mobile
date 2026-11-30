import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _institution = TextEditingController();
  final _program = TextEditingController();
  final _start = TextEditingController();
  final _end = TextEditingController();
  final _website = TextEditingController();
  final _description = TextEditingController();
  bool _isOngoing = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    for (final controller in [
      _institution,
      _program,
      _start,
      _end,
      _website,
      _description,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _validateYear(String? value) {
    final text = value?.trim() ?? '';
    final year = int.tryParse(text);
    if (text.length != 4 || year == null || year <= 0) {
      return 'Masukkan tahun 4 digit yang valid!';
    }
    return null;
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _saveEducation() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      final allowed = await ensureLoggedIn(context);
      if (!mounted || !allowed) return;
      final token = context.read<AuthState>().token;
      if (token == null) return;
      final education = Education(
        institution: _institution.text.trim(),
        program: _program.text.trim(),
        startYear: int.parse(_start.text),
        endYear: _isOngoing ? null : int.parse(_end.text),
        website: _website.text.trim(),
        description: _description.text.trim(),
      );
      await context.read<ApiClient>().createEducation(education, token: token);
      if (!mounted) return;
      _message('Edukasi berhasil ditambahkan!');
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        context.read<AuthState>().clearSession();
        _message('Sesi login berakhir. Silakan login kembali.');
        await ensureLoggedIn(context);
      } else if (error.statusCode == 403) {
        _message('Anda tidak memiliki izin untuk menambahkan edukasi.');
      } else {
        _message('Gagal menambahkan edukasi (${error.statusCode}).');
      }
    } catch (_) {
      if (!mounted) return;
      _message('Gagal terhubung ke server.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool enabled = true,
    bool year = false,
    int? maxLength,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        enabled: enabled && !_isSubmitting,
        maxLength: year ? 4 : maxLength,
        maxLines: maxLines,
        keyboardType: year ? TextInputType.number : TextInputType.text,
        inputFormatters: year ? [FilteringTextInputFormatter.digitsOnly] : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Edukasi'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Informasi Pendidikan',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                _field(
                  _institution,
                  'Nama Institusi',
                  maxLength: 255,
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Nama institusi tidak boleh kosong!'
                      : null,
                ),
                _field(_program, 'Program Studi (opsional)', maxLength: 255),
                _field(
                  _start,
                  'Tahun Mulai',
                  year: true,
                  validator: _validateYear,
                ),
                SwitchListTile(
                  title: const Text('Masih menempuh pendidikan'),
                  subtitle: const Text('Aktifkan jika belum lulus'),
                  value: _isOngoing,
                  onChanged: _isSubmitting
                      ? null
                      : (value) {
                          setState(() {
                            _isOngoing = value;
                            if (value) _end.clear();
                          });
                        },
                ),
                _field(
                  _end,
                  'Tahun Selesai',
                  year: true,
                  enabled: !_isOngoing,
                  validator: (value) {
                    if (_isOngoing) return null;
                    final error = _validateYear(value);
                    if (error != null) return error;
                    final start = int.tryParse(_start.text);
                    if (start != null && int.parse(value!) < start) {
                      return 'Tahun selesai tidak boleh lebih awal';
                    }
                    return null;
                  },
                ),
                _field(
                  _website,
                  'Website (opsional)',
                  maxLength: 200,
                  validator: (value) {
                    final text = (value ?? '').trim();
                    if (text.isEmpty) return null;
                    final uri = Uri.tryParse(text);
                    if (uri == null ||
                        uri.host.isEmpty ||
                        !['http', 'https'].contains(uri.scheme)) {
                      return 'Masukkan URL HTTP atau HTTPS yang valid!';
                    }
                    return null;
                  },
                ),
                _field(_description, 'Deskripsi (opsional)', maxLines: 3),
                ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _saveEducation,
                  icon: const Icon(Icons.save),
                  label: Text(_isSubmitting ? 'Menyimpan...' : 'Simpan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
