import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Analytics events recorded by the studio.
///
/// Names are stable identifiers written to disk — renaming one breaks
/// historical data, so add new values instead of editing existing ones.
enum StudioEvent {
  appOpen('app_open'),
  moduleEnter('module_enter'),
  moduleExit('module_exit'),
  artworkSaved('artwork_saved'),
  lessonCompleted('lesson_completed'),
  challengeCompleted('challenge_completed'),
  animationPlayed('animation_played'),
  artworkExported('artwork_exported'),
  parentCenterOpened('parent_center_opened');

  const StudioEvent(this.id);

  final String id;
}

/// Append-only, on-device analytics log.
///
/// Deliberately makes no network calls: the "zero data collection, fully
/// offline" promise is a product differentiator, and staying offline also
/// keeps the app outside ICP/App filing scope. Everything written here stays
/// in the app support directory and is only read back by the parent center.
///
/// Storage layout: `little_artist/analytics/YYYY-MM-DD.jsonl`, one JSON object
/// per line. Daily files keep reads cheap and let old data be pruned by date.
class AnalyticsService {
  AnalyticsService({
    Future<Directory> Function()? directoryProvider,
    DateTime Function()? clock,
  }) : _directoryProvider = directoryProvider ?? getApplicationSupportDirectory,
       _clock = clock ?? DateTime.now;

  final Future<Directory> Function() _directoryProvider;
  final DateTime Function() _clock;

  /// Shared instance used by widgets that are too deep to receive one by
  /// constructor. Tests construct their own with injected clock/directory.
  ///
  /// A single instance matters: `sessionId` is derived per instance, so two
  /// live services would split one app run into two sessions.
  static final AnalyticsService shared = AnalyticsService();

  /// Identifies one app run so sessions can be counted without any user id.
  late final String sessionId = _clock()
      .microsecondsSinceEpoch
      .toRadixString(36);

  Directory? _root;
  bool _enabled = true;
  Future<void> _writes = Future.value();

  /// Retention window for the on-device log. Older files are pruned on open.
  static const retentionDays = 180;

  bool get isEnabled => _enabled;

  /// Lets the parent center switch recording off entirely.
  void setEnabled(bool value) => _enabled = value;

  Future<Directory?> _ensureRoot() async {
    if (_root != null) return _root;
    try {
      final support = await _directoryProvider();
      final root = Directory('${support.path}/little_artist/analytics');
      await root.create(recursive: true);
      _root = root;
      return root;
    } catch (_) {
      // Widget tests and unsupported platforms have no path_provider binding.
      return null;
    }
  }

  String _dayKey(DateTime time) {
    final local = time.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }

  /// Records one event. Never throws and never blocks the UI.
  Future<void> log(
    StudioEvent event, {
    Map<String, Object?> properties = const {},
  }) {
    if (!_enabled) return Future.value();
    final now = _clock();
    final entry = <String, Object?>{
      'event': event.id,
      'at': now.toUtc().toIso8601String(),
      'session': sessionId,
      if (properties.isNotEmpty) 'props': properties,
    };
    final operation = _writes.then((_) => _append(now, entry));
    _writes = operation.catchError((Object _) {});
    return operation;
  }

  Future<void> _append(DateTime now, Map<String, Object?> entry) async {
    final root = await _ensureRoot();
    if (root == null) return;
    final file = File('${root.path}/${_dayKey(now)}.jsonl');
    await file.writeAsString(
      '${jsonEncode(entry)}\n',
      mode: FileMode.append,
      flush: true,
    );
  }

  /// Convenience wrapper for module dwell time.
  Future<void> logModuleExit(String module, Duration dwell) => log(
    StudioEvent.moduleExit,
    properties: {'module': module, 'seconds': dwell.inSeconds},
  );

  /// Reads every recorded event, oldest day first. Used by the growth report.
  Future<List<Map<String, Object?>>> readAll({int? lastDays}) async {
    final root = await _ensureRoot();
    if (root == null) return const [];
    try {
      final files =
          root
              .listSync()
              .whereType<File>()
              .where((file) => file.path.endsWith('.jsonl'))
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      final selected = lastDays == null || lastDays >= files.length
          ? files
          : files.sublist(files.length - lastDays);
      final events = <Map<String, Object?>>[];
      for (final file in selected) {
        for (final line in await file.readAsLines()) {
          if (line.trim().isEmpty) continue;
          try {
            events.add(
              (jsonDecode(line) as Map<String, dynamic>).cast<String, Object?>(),
            );
          } catch (_) {
            // Skip a partially flushed line rather than losing the whole day.
          }
        }
      }
      return events;
    } catch (_) {
      return const [];
    }
  }

  /// Deletes log files older than [retentionDays]. Safe to call on every open.
  Future<void> pruneOldLogs() async {
    final root = await _ensureRoot();
    if (root == null) return;
    final cutoff = _clock().subtract(const Duration(days: retentionDays));
    final cutoffKey = _dayKey(cutoff);
    try {
      for (final file in root.listSync().whereType<File>()) {
        final name = file.uri.pathSegments.last;
        if (!name.endsWith('.jsonl')) continue;
        if (name.substring(0, name.length - 6).compareTo(cutoffKey) < 0) {
          await file.delete();
        }
      }
    } catch (_) {
      // Pruning is best-effort housekeeping.
    }
  }

  /// Removes every recorded event. Backs the parent center "clear data" action.
  Future<void> clear() async {
    final root = await _ensureRoot();
    if (root == null) return;
    try {
      for (final file in root.listSync().whereType<File>()) {
        if (file.path.endsWith('.jsonl')) await file.delete();
      }
    } catch (_) {
      // Ignore: the caller has no recovery path for a failed cleanup.
    }
  }
}
