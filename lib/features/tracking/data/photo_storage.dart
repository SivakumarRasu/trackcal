import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'photo_storage_io.dart'
    if (dart.library.js_interop) 'photo_storage_web.dart'
    as platform;

Future<String> saveProgressPhoto(XFile image) =>
    platform.saveProgressPhoto(image);

Future<void> deleteProgressPhoto(String path) =>
    platform.deleteProgressPhoto(path);

Widget progressPhotoImage(String path) => platform.progressPhotoImage(path);
