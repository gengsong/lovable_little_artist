import 'dart:typed_data';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Rect;
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class GalleryExportService {
  const GalleryExportService._();

  static const albumName = 'Little Art Studio';

  static Future<void> savePng(Uint8List bytes, {required String name}) async {
    final hasAccess = await Gal.hasAccess(toAlbum: true);
    final granted = hasAccess || await Gal.requestAccess(toAlbum: true);
    if (!granted) {
      throw Exception('Gallery permission denied');
    }
    await Gal.putImageBytes(bytes, album: albumName, name: name);
  }

  static Future<String> saveStoryFile(
    Uint8List bytes, {
    required String fileName,
  }) async {
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory('${root.path}/story_exports');
    await directory.create(recursive: true);
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  /// Writes [bytes] to a cache file that the OS share sheet can read.
  ///
  /// Deliberately the cache directory, not documents: a shared film is a
  /// throwaway copy of data the app already owns, and leaving copies in
  /// documents would grow the backup footprint of a kids app forever.
  static Future<String> writeShareableFile(
    Uint8List bytes, {
    required String fileName,
  }) async {
    final root = await getTemporaryDirectory();
    final directory = Directory('${root.path}/shares');
    await directory.create(recursive: true);
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  /// Hands a file to the OS share sheet.
  ///
  /// [origin] anchors the popover on iPad and macOS; without it the sheet
  /// appears in the middle of the screen, detached from the button that was
  /// tapped. Since this app runs landscape on tablets, that matters here.
  static Future<bool> shareFile(
    String path, {
    required String mimeType,
    String? text,
    String? subject,
    Rect? origin,
  }) async {
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path, mimeType: mimeType)],
        text: text,
        subject: subject,
        sharePositionOrigin: origin,
      ),
    );
    return result.status != ShareResultStatus.dismissed;
  }
}
