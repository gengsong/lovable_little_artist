import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lovable_little_artist/services/analytics_service.dart';

void main() {
  late Directory directory;
  Future<Directory> provider() async => directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('little_artist_events_');
  });

  tearDown(() async {
    if (directory.existsSync()) await directory.delete(recursive: true);
  });

  test('writes one JSON line per event and reads them back in order', () async {
    final service = AnalyticsService(directoryProvider: provider);

    await service.log(StudioEvent.appOpen);
    await service.log(
      StudioEvent.artworkSaved,
      properties: {'source': 'free', 'strokes': 12},
    );
    await service.logModuleExit('draw', const Duration(seconds: 95));

    final events = await service.readAll();
    expect(events.map((event) => event['event']), [
      'app_open',
      'artwork_saved',
      'module_exit',
    ]);
    expect(
      (events[1]['props'] as Map<String, Object?>)['strokes'],
      12,
    );
    expect(
      (events[2]['props'] as Map<String, Object?>)['seconds'],
      95,
    );
    // Every entry carries the same session id so runs can be counted.
    expect(events.map((event) => event['session']).toSet(), hasLength(1));
  });

  test('stores nothing while disabled', () async {
    final service = AnalyticsService(directoryProvider: provider)
      ..setEnabled(false);

    await service.log(StudioEvent.appOpen);

    expect(service.isEnabled, isFalse);
    expect(await service.readAll(), isEmpty);
  });

  test('groups events into one file per local day', () async {
    var now = DateTime(2026, 8, 20, 9);
    final service = AnalyticsService(
      directoryProvider: provider,
      clock: () => now,
    );

    await service.log(StudioEvent.appOpen);
    now = DateTime(2026, 8, 21, 9);
    await service.log(StudioEvent.appOpen);

    final root = Directory('${directory.path}/little_artist/analytics');
    final names =
        root
            .listSync()
            .map((entity) => entity.uri.pathSegments.last)
            .toList()
          ..sort();
    expect(names, ['2026-08-20.jsonl', '2026-08-21.jsonl']);
  });

  test('lastDays keeps only the most recent day files', () async {
    var now = DateTime(2026, 8, 20, 9);
    final service = AnalyticsService(
      directoryProvider: provider,
      clock: () => now,
    );

    await service.log(StudioEvent.appOpen);
    now = DateTime(2026, 8, 21, 9);
    await service.log(StudioEvent.moduleEnter, properties: {'module': 'draw'});

    final recent = await service.readAll(lastDays: 1);
    expect(recent, hasLength(1));
    expect(recent.single['event'], 'module_enter');
  });

  test('pruneOldLogs drops files past the retention window', () async {
    var now = DateTime(2026, 1, 1, 9);
    final service = AnalyticsService(
      directoryProvider: provider,
      clock: () => now,
    );

    await service.log(StudioEvent.appOpen);
    now = now.add(const Duration(days: AnalyticsService.retentionDays + 5));
    await service.log(StudioEvent.appOpen);
    await service.pruneOldLogs();

    final remaining = await service.readAll();
    expect(remaining, hasLength(1));
    final root = Directory('${directory.path}/little_artist/analytics');
    expect(root.listSync(), hasLength(1));
  });

  test('skips corrupt lines instead of losing the whole day', () async {
    final service = AnalyticsService(directoryProvider: provider);
    await service.log(StudioEvent.appOpen);

    final root = Directory('${directory.path}/little_artist/analytics');
    final file = root.listSync().whereType<File>().single;
    await file.writeAsString('{not json\n', mode: FileMode.append);
    await service.log(StudioEvent.parentCenterOpened);

    final events = await service.readAll();
    expect(events.map((event) => event['event']), [
      'app_open',
      'parent_center_opened',
    ]);
  });

  test('clear removes every recorded event', () async {
    final service = AnalyticsService(directoryProvider: provider);
    await service.log(StudioEvent.appOpen);

    await service.clear();

    expect(await service.readAll(), isEmpty);
  });

  test('never throws when no storage directory is available', () async {
    final service = AnalyticsService(
      directoryProvider: () async => throw const FileSystemException('no path'),
    );

    await expectLater(service.log(StudioEvent.appOpen), completes);
    expect(await service.readAll(), isEmpty);
  });

  test('event ids are stable and unique', () {
    final ids = StudioEvent.values.map((event) => event.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    // Ids are written to disk; renaming one silently breaks history.
    expect(ids, contains('artwork_saved'));
    expect(jsonEncode(ids), isNot(contains('null')));
  });
}
