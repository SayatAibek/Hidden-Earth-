import 'dart:typed_data';

abstract interface class ProfilePhotoStore {
  Future<Uint8List?> read();

  Future<void> write(Uint8List bytes);

  Future<void> clear();
}
