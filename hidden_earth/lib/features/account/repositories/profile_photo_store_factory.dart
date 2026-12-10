import 'profile_photo_store.dart';
import 'profile_photo_store_web.dart'
    if (dart.library.io) 'profile_photo_store_io.dart'
    as platform;

ProfilePhotoStore createProfilePhotoStore() {
  return platform.createProfilePhotoStore();
}
