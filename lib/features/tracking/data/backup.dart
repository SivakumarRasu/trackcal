import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../domain/tracking.dart';
import 'journal_repository.dart';

class JournalBackup {
  const JournalBackup(this.repo);
  final JournalRepository repo;
  Future<void> share(bool csv, Rect origin) async {
    final entries = await repo.export();
    final temp = await getTemporaryDirectory();
    final file = File(
      p.join(
        temp.path,
        'nutritrack-${DateTime.now().millisecondsSinceEpoch}.${csv ? 'csv' : 'json'}',
      ),
    );
    final content = csv
        ? _csv(entries)
        : jsonEncode({
            'version': 1,
            'entries': entries.map((e) => e.toJson()).toList(),
          });
    try {
      await file.writeAsString(content);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], sharePositionOrigin: origin),
      );
    } finally {
      if (await file.exists()) await file.delete();
    }
  }

  String _csv(List<Entry> entries) {
    String cell(Object? value) {
      var text = value?.toString() ?? '';
      if (RegExp(r'^\s*[=+@-]|^[\t\r\n]').hasMatch(text)) text = "'$text";
      return '"${text.replaceAll('"', '""')}"';
    }

    return [
      [
        'Day',
        'Type',
        'Name',
        'Meal',
        'Amount',
        'Grams',
        ...nutrients,
        'Details',
      ],
      for (final e in entries)
        [
          e.day,
          e.kind,
          e.name,
          e.data['meal'],
          e.number('amount'),
          e.number('grams'),
          ...e.values,
          jsonEncode(e.data),
        ],
    ].map((row) => row.map(cell).join(',')).join('\r\n');
  }

  Future<List<Entry>?> pick() async {
    final selection = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (selection.isEmpty) return null;
    final path = selection.single.path;
    if (path == null) throw const FormatException('File unavailable');
    final file = File(path);
    if (await file.length() > 5 * 1024 * 1024) {
      throw const FormatException('Backup exceeds limit');
    }
    final document =
        jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    if (document['version'] != 1) {
      throw const FormatException('Backup version unsupported');
    }
    final rows = (document['entries'] as List).cast<Map<String, dynamic>>();
    if (rows.length > 20000) throw const FormatException('Too many entries');
    return rows.map(Entry.fromJson).where((e) => e.kind != 'photo').toList();
  }
}
