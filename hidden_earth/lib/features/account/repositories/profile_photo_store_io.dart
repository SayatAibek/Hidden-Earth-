import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'profile_photo_store.dart';

ProfilePhotoStore createProfilePhotoStore() {
  return FileProfilePhotoStore();
}

class FileProfilePhotoStore implements ProfilePhotoStore {
  Future<File> _file() async {
    final directory = await getApplicationDocumentsDirectory();

    return File('${directory.path}/hidden_earth_profile_photo.jpg');
  }

  @override
  Future<Uint8List?> read() async {
    final file = await _file();

    if (!await file.exists()) {
      return null;
    }

    return file.readAsBytes();
  }

  @override
  Future<void> write(Uint8List bytes) async {
    final file = await _file();

    await file.writeAsBytes(bytes, flush: true);
  }

  @override
  Future<void> clear() async {
    final file = await _file();

    if (await file.exists()) {
      await file.delete();
    }
  }
}
