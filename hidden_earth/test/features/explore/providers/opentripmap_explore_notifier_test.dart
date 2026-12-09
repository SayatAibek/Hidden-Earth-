import 'package:flutter_test/flutter_test.dart';

import 'package:hidden_earth/core/api/api_exception.dart';
import 'package:hidden_earth/features/explore/providers/opentripmap_explore_notifier.dart';
import 'package:hidden_earth/features/explore/repositories/fake_opentripmap_repository.dart';

void main() {
  group('OpenTripMapExploreNotifier', () {
    test('loads places successfully', () async {
      final notifier = OpenTripMapExploreNotifier(FakeOpenTripMapRepository());

      await notifier.search('');

      expect(notifier.isLoading, isFalse);
      expect(notifier.places, isNotEmpty);
      expect(notifier.error, isNull);

      notifier.dispose();
    });

    test('handles no connection', () async {
      final repository = FakeOpenTripMapRepository(
        failure: const NoConnectionException(),
      );

      final notifier = OpenTripMapExploreNotifier(repository);

      await notifier.search('');

      expect(notifier.error, isA<NoConnectionException>());
      expect(notifier.isLoading, isFalse);

      notifier.dispose();
    });

    test('empty searches have empty state', () async {
      final notifier = OpenTripMapExploreNotifier(FakeOpenTripMapRepository());

      await notifier.search('NotInRegion');

      expect(notifier.isEmpty, isTrue);

      notifier.dispose();
    });

    test('retry recovers after failure', () async {
      final repo = FakeOpenTripMapRepository(
        failure: const NoConnectionException(),
      );

      final notifier = OpenTripMapExploreNotifier(repo);

      await notifier.search('');

      expect(notifier.error, isNotNull);

      repo.failure = null;

      await notifier.retry();

      expect(notifier.error, isNull);
      expect(notifier.places, isNotEmpty);

      notifier.dispose();
    });

    test('changing region changes loaded places', () async {
      final notifier = OpenTripMapExploreNotifier(FakeOpenTripMapRepository());

      await notifier.selectRegion(ExploreRegion.cappadocia);

      expect(notifier.region, ExploreRegion.cappadocia);
      expect(notifier.places.map((p) => p.name), contains('Love Valley'));

      notifier.dispose();
    });
  });
}
