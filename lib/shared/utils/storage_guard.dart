import 'dart:async';




void ignoreStorageError(Future<void> operation) {
  unawaited(operation.catchError((Object _) {}));
}

String localDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
