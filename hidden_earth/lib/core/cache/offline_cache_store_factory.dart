import 'offline_cache_store.dart';

import 'offline_cache_store_web.dart'
    if (dart.library.io) 'offline_cache_store_io.dart'
    as platform;

OfflineCacheStore createOfflineCacheStore() {
  return platform.createOfflineCacheStore();
}
