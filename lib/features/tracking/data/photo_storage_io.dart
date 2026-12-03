import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

Future<String> saveProgressPhoto(XFile image) async {
  final support = await getApplicationSupportDirectory();
  final directory = await Directory(
    p.join(support.path, 'progress'),
  ).create(recursive: true);
  final path = p.join(directory.path, const Uuid().v4());
  await image.saveTo(path);
  return path;
}

Future<void> deleteProgressPhoto(String path) async {
  final file = File(path);
  if (await file.exists()) await file.delete();
}

Widget progressPhotoImage(String path) => Image.file(
  File(path),
  width: 48,
  height: 48,
  fit: BoxFit.cover,
  errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
);
