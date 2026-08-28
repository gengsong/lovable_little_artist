import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lovable_little_artist/local_artist_store.dart';

void main() {
  late Directory directory;
  late LocalArtistStore store;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp(
      'little_artist_draft_queue_test_',
    );
    store = LocalArtistStore(directoryProvider: () async => directory);
  });

  tearDown(() async {
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  test('draft operations preserve their invocation order', () async {
    final largePayload = List.filled(250000, 'a').join();

    final firstSave = store.saveDraft('free-drawing', {
      'revision': 1,
      'payload': largePayload,
    });
    final deletion = store.deleteDraft('free-drawing');
    final finalSave = store.saveDraft('free-drawing', {'revision': 2});
    final queuedLoad = store.loadDraft('free-drawing');

    expect((await queuedLoad)?['revision'], 2);
    await Future.wait([firstSave, deletion, finalSave]);

    final restoredStore = LocalArtistStore(
      directoryProvider: () async => directory,
    );
    expect((await restoredStore.loadDraft('free-drawing'))?['revision'], 2);
  });

  test('delete cannot be overtaken by pending saves', () async {
    final largePayload = List.filled(100000, 'b').join();
    final pendingSaves = List.generate(
      8,
      (index) => store.saveDraft('free-drawing', {
        'revision': index,
        'payload': largePayload,
      }),
    );
    final deletion = store.deleteDraft('free-drawing');

    await Future.wait([...pendingSaves, deletion]);

    expect(await store.loadDraft('free-drawing'), isNull);
    expect(
      await File(
        '${directory.path}/little_artist/drafts/free-drawing.json',
      ).exists(),
      isFalse,
    );
  });
}
