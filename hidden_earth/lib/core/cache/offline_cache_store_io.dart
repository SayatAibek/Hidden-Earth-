import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'offline_cache_store.dart';

class FileOfflineCacheStore implements OfflineCacheStore {
  Future<File> _getFile(String key) async {
    final directory = await getApplicationSupportDirectory();

    final cacheDirectory = Directory(
      '${directory.path}/hidden_earth_places_cache',
    );

    await cacheDirectory.create(recursive: true);

    final safeName = base64Url.encode(utf8.encode(key)).replaceAll('=', '');

    return File('${cacheDirectory.path}/$safeName.json');
  }

  @override
  Future<String?> read(String key) async {
    final file = await _getFile(key);

    if (!await file.exists()) {
      return null;
    }

    return file.readAsString();
  }

  @override
  Future<void> write(String key, String value) async {
    final file = await _getFile(key);

    await file.writeAsString(value, flush: true);
  }
}

OfflineCacheStore createOfflineCacheStore() {
  return FileOfflineCacheStore();
}
