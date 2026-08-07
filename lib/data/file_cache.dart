import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Disk cache for JSON that is too big to sit in [SharedPreferences] --
/// recitation segments run to hundreds of KB per surah, and prefs
/// keeps every value in memory. Scalars and settings still live in prefs.
///
/// Reads and writes never throw: a cache miss and a broken cache are the same
/// thing to every caller, and a failed write just means the next read refetches.
class FileCache {
  static Directory? _dir;

  static Future<Directory?> _directory() async {
    if (kIsWeb) return null;
    if (_dir != null) return _dir;
    try {
      final base = await getApplicationDocumentsDirectory();
      _dir = await Directory('${base.path}/cache').create(recursive: true);
      return _dir;
    } catch (_) {
      return null;
    }
  }

  static Future<File?> _file(String key) async {
    final dir = await _directory();
    if (dir == null) return null;
    // Keys are built from ints and verse keys ("qul_7_2:255"); ':' is not
    // a legal filename character on Windows, and '/' would escape the folder.
    final safe = key.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_');
    return File('${dir.path}/$safe.json');
  }

  static Future<String?> read(String key) async {
    try {
      final file = await _file(key);
      if (file == null || !await file.exists()) return null;
      return await file.readAsString();
    } catch (_) {
      return null;
    }
  }

  static Future<void> write(String key, String json) async {
    try {
      final file = await _file(key);
      await file?.writeAsString(json);
    } catch (_) {
      // Cache writes are best-effort; a full disk must not break reading.
    }
  }

  static Future<void> evictPrefix(String prefix) async {
    try {
      final dir = await _directory();
      if (dir == null) return;
      await for (final entry in dir.list()) {
        if (entry is File && entry.uri.pathSegments.last.startsWith(prefix)) {
          await entry.delete();
        }
      }
    } catch (_) {
      // ignore
    }
  }
}
