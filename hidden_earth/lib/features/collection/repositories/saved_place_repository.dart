import '../models/saved_place.dart';

abstract interface class SavedPlaceRepository {
  Future<List<SavedPlace>> getAll();

  Future<SavedPlace> getById(String id);

  Future<SavedPlace> create(SavedPlace place);

  Future<SavedPlace> update(SavedPlace place);

  Future<void> deleteById(String id);
}
