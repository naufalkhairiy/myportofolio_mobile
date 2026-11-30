import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';

class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({super.key, required this.education});

  final Education education;

  @override
  Widget build(BuildContext context) {
    final fields = <String, String>{
      'ID': education.id ?? '-',
      'Institusi': education.institution,
      'Program Studi': education.program,
      'Tahun Mulai': '${education.startYear}',
      'Tahun Selesai': education.endYear?.toString() ?? 'Masih berlangsung',
      'Website': education.website,
      'Deskripsi': education.description,
      'Jumlah Star': '${education.starCount}',
      'Star oleh pengguna': education.isStarred ? 'Ya' : 'Tidak (data publik)',
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Edukasi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final field in fields.entries)
            Card(
              child: ListTile(
                title: Text(field.key),
                subtitle: SelectableText(field.value.isEmpty ? '-' : field.value),
              ),
            ),
        ],
      ),
    );
  }
}
