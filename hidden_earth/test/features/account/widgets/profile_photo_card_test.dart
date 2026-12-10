import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_earth/features/account/repositories/profile_photo_store.dart';
import 'package:hidden_earth/features/account/widgets/profile_photo_card.dart';

class MemoryPhotoStore implements ProfilePhotoStore {
  Uint8List? data;

  @override
  Future<Uint8List?> read() async => data;

  @override
  Future<void> write(Uint8List bytes) async {
    data = bytes;
  }

  @override
  Future<void> clear() async {
    data = null;
  }
}

void main() {
  testWidgets('Profile photo shows Camera and Gallery', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ProfilePhotoCard(store: MemoryPhotoStore())),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
    expect(find.text('Remove'), findsNothing);
  });

  test('Photo storage supports saving and deleting', () async {
    final store = MemoryPhotoStore();
    final bytes = Uint8List.fromList([1, 2, 3]);

    await store.write(bytes);

    expect(await store.read(), bytes);

    await store.clear();

    expect(await store.read(), isNull);
  });
}
