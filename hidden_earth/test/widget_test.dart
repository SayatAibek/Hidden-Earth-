import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:hidden_earth/features/explore/providers/opentripmap_explore_notifier.dart';
import 'package:hidden_earth/features/explore/repositories/fake_opentripmap_repository.dart';
import 'package:hidden_earth/features/explore/repositories/opentripmap_source.dart';
import 'package:hidden_earth/features/explore/screens/opentripmap_explore_screen.dart';

void main() {
  testWidgets('Explore loads and shows place names', (tester) async {
    final OpenTripMapSource source = FakeOpenTripMapRepository();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<OpenTripMapSource>.value(value: source),
          ChangeNotifierProvider<OpenTripMapExploreNotifier>(
            create: (_) => OpenTripMapExploreNotifier(source),
          ),
        ],
        child: const MaterialApp(home: OpenTripMapExploreScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Hidden Earth'), findsOneWidget);

    expect(find.text('Discover hidden places'), findsOneWidget);

    expect(find.text('Salar de Uyuni'), findsWidgets);

    expect(find.byType(TextField), findsOneWidget);
  });
}
