import 'package:flutter_test/flutter_test.dart';

import 'package:hidden_earth/features/collection/models/saved_place.dart';
import 'package:hidden_earth/features/collection/providers/collection_notifier.dart';
import 'package:hidden_earth/features/collection/repositories/fake_saved_place_repository.dart';

void main() {
  group('CollectionNotifier', () {
    late FakeSavedPlaceRepository repository;
    late CollectionNotifier notifier;

    setUp(() {
      repository = FakeSavedPlaceRepository();
      notifier = CollectionNotifier(repository);
    });

    tearDown(() {
      notifier.dispose();
    });

    const draft = SavedPlace(
      placeId: 'R1769713',
      name: 'Salar de Uyuni',
      country: 'Bolivia',
      category: 'Nature',
    );

    test('loads empty collection', () async {
      await notifier.load();

      expect(notifier.isLoading, false);
      expect(notifier.isEmpty, true);
      expect(notifier.places, isEmpty);
      expect(notifier.error, isNull);
    });

    test('saves a new place', () async {
      final success = await notifier.savePlace(draft);

      expect(success, true);
      expect(notifier.places.length, 1);
      expect(notifier.isSaved('R1769713'), true);
    });

    test('prevents duplicate places', () async {
      await notifier.savePlace(draft);

      final second = await notifier.savePlace(draft);

      expect(second, false);
      expect(notifier.places.length, 1);
      expect(notifier.error, isNotNull);
    });

    test('updates a saved place', () async {
      await notifier.savePlace(draft);

      final original = notifier.places.first;

      final updated = SavedPlace(
        id: original.id,
        placeId: original.placeId,
        name: original.name,
        country: original.country,
        category: original.category,
        status: 'visited',
        notes: 'Amazing place!',
        rating: 5,
      );

      final success = await notifier.updatePlace(updated);

      expect(success, true);
      expect(notifier.places.first.status, 'visited');
      expect(notifier.places.first.notes, 'Amazing place!');
      expect(notifier.places.first.rating, 5);
    });

    test('deletes a saved place', () async {
      await notifier.savePlace(draft);

      final id = notifier.places.first.id!;

      final success = await notifier.deletePlace(id);

      expect(success, true);
      expect(notifier.places, isEmpty);
      expect(notifier.isSaved('R1769713'), false);
    });

    test('reloads saved places from repository', () async {
      await repository.create(draft);

      await notifier.load();

      expect(notifier.places.length, 1);
      expect(notifier.places.first.name, 'Salar de Uyuni');
    });
  });
}
