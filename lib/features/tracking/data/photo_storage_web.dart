import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

Future<String> saveProgressPhoto(XFile image) =>
    throw UnsupportedError('Progress photos are unavailable in a browser.');

Future<void> deleteProgressPhoto(String path) =>
    throw UnsupportedError('Progress photos are unavailable in a browser.');

Widget progressPhotoImage(String path) => const SizedBox(
  width: 48,
  height: 48,
  child: Icon(Icons.image_not_supported_outlined),
);
