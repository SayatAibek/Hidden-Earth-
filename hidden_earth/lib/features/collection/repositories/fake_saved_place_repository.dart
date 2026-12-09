import '../models/saved_place.dart';
import 'saved_place_repository.dart';

class FakeSavedPlaceRepository implements SavedPlaceRepository {
  final List<SavedPlace> _items = [];
  int _nextId = 1;

  @override
  Future<List<SavedPlace>> getAll() async {
    return List.unmodifiable(_items);
  }

  @override
  Future<SavedPlace> getById(String id) async {
    return _items.firstWhere((place) => place.id == id);
  }

  @override
  Future<SavedPlace> create(SavedPlace place) async {
    final saved = SavedPlace(
      id: (_nextId++).toString(),
      placeId: place.placeId,
      name: place.name,
      country: place.country,
      category: place.category,
      visitDate: place.visitDate,
      budget: place.budget,
      status: place.status,
      rating: place.rating,
      notes: place.notes,
      imageUrl: place.imageUrl,
    );

    _items.add(saved);
    return saved;
  }

  @override
  Future<SavedPlace> update(SavedPlace place) async {
    final index = _items.indexWhere((item) => item.id == place.id);

    if (index == -1) {
      throw StateError('Saved place not found');
    }

    _items[index] = place;
    return place;
  }

  @override
  Future<void> deleteById(String id) async {
    _items.removeWhere((place) => place.id == id);
  }
}
