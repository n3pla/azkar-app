import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/hadith_store.dart';
import '../models/hadith.dart';

/// The 39 hadith collections, all of them shipped with the app.
///
/// The packs are gzipped SQLite files under `assets/hadith/packs/` (see
/// `tool/fetch_hadith_packs.py`), so the whole library is readable on a device
/// that has never had a network connection -- nothing here touches the
/// network. What a book still needs before it can be read is *unpacking*:
/// sqflite opens a file path, and an asset inside the app bundle is not one.
///
/// Unpacking is deferred to the first open rather than done at install. The
/// packs are 74 MB gzipped but roughly 162 MB expanded; unpacking everything
/// up front would spend that on books the reader never opens.
class HadithLibraryController extends ChangeNotifier {
  /// {slug: sha of the pack it was unpacked from}. The sha is what makes an
  /// app update that ships revised text actually take effect -- without it a
  /// stale database from the previous version would sit there forever.
  static const _unpackedKey = 'hadith_unpacked';
  static const _manifestAsset = 'assets/hadith/books.json';

  static String packAsset(String slug) => 'assets/hadith/packs/$slug.db.gz';

  List<HadithBook> _books = const [];
  List<HadithBook> get books => _books;

  Map<String, String> _unpacked = const {};
  final Set<String> _preparing = {};
  final Map<String, String> _errors = {};

  /// Whether the book is expanded on disk and matches the bundled pack.
  /// Not "available": every book is available, this is only about whether the
  /// next open has to unpack first.
  bool isUnpacked(String slug) => _unpacked.containsKey(slug);

  /// Being unpacked right now, so the reader can show progress.
  bool isPreparing(String slug) => _preparing.contains(slug);

  String? errorFor(String slug) => _errors[slug];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _unpacked = _decodeUnpacked(prefs.getString(_unpackedKey));
    // The bundled manifest is the only manifest: it has to describe exactly
    // the packs this build ships, so there is nothing to refresh from.
    _books = await _loadBundledManifest();
    notifyListeners();
    await _pruneMissing();
  }

  /// Drops entries whose file was removed outside the app (cleared storage,
  /// restored backup) so the next open unpacks again instead of failing.
  Future<void> _pruneMissing() async {
    if (kIsWeb || _unpacked.isEmpty) return;
    final present = <String, String>{};
    for (final entry in _unpacked.entries) {
      if (await HadithStore.isUnpacked(entry.key)) {
        present[entry.key] = entry.value;
      }
    }
    if (present.length != _unpacked.length) {
      _unpacked = present;
      await _persistUnpacked();
      notifyListeners();
    }
  }

  /// Expands [book] from the bundle if it is not already on disk and current.
  /// Returns whether it is ready to open.
  Future<bool> ensureUnpacked(HadithBook book) async {
    if (_unpacked[book.slug] == book.sha &&
        await HadithStore.isUnpacked(book.slug)) {
      return true;
    }
    if (_preparing.contains(book.slug)) return false;

    _errors.remove(book.slug);
    _preparing.add(book.slug);
    notifyListeners();
    try {
      await _expand(book.slug);
      _unpacked = {..._unpacked, book.slug: book.sha};
      await _persistUnpacked();
      return true;
    } catch (e) {
      _errors[book.slug] = e.toString();
      return false;
    } finally {
      _preparing.remove(book.slug);
      notifyListeners();
    }
  }

  /// The asset's bytes, sliced with the view's own offset and length.
  ///
  /// NOT `data.buffer.asUint8List()`: that ignores the view and hands back the
  /// whole underlying allocation. Under `flutter test` a loaded asset covers
  /// its buffer exactly, so the two are identical and the bug is invisible; on
  /// Android the asset arrives as a view into a larger buffer, so the gzip
  /// decoder was being fed trailing bytes the pack does not own. That was the
  /// "Couldn't open this book" that only ever happened on a real device.
  static Uint8List packBytes(ByteData data) =>
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);

  /// Gunzips the bundled pack into the books directory.
  ///
  /// Streamed in slices rather than handed to `gzip.decode` whole: the biggest
  /// book expands to about 28 MB, and inflating that in one synchronous call
  /// on the UI isolate drops frames. Slicing lets the decoder yield.
  static Future<void> _expand(String slug) async {
    final packed = packBytes(await rootBundle.load(packAsset(slug)));
    final destination = await HadithStore.bookFile(slug);
    await destination.parent.create(recursive: true);

    // Written to a temporary name and renamed on success, so an interrupted
    // unpack can never leave a half-written database that looks complete.
    final temp = File('${destination.path}.tmp');
    final sink = temp.openWrite();
    try {
      const slice = 256 * 1024;
      await Stream<List<int>>.fromIterable([
        for (var i = 0; i < packed.length; i += slice)
          Uint8List.sublistView(
            packed,
            i,
            i + slice < packed.length ? i + slice : packed.length,
          ),
      ]).transform(gzip.decoder).pipe(sink);
    } catch (_) {
      await sink.close();
      if (await temp.exists()) await temp.delete();
      rethrow;
    }
    if (await destination.exists()) await destination.delete();
    await temp.rename(destination.path);
  }

  /// Removes the expanded copy to reclaim disk. The book stays available --
  /// the next open unpacks it again from the bundle.
  Future<void> evict(String slug) async {
    final file = await HadithStore.bookFile(slug);
    if (await file.exists()) await file.delete();
    final temp = File('${file.path}.tmp');
    if (await temp.exists()) await temp.delete();
    _unpacked = {..._unpacked}..remove(slug);
    await _persistUnpacked();
    notifyListeners();
  }

  Future<List<HadithBook>> _loadBundledManifest() async {
    try {
      return _decodeManifest(await rootBundle.loadString(_manifestAsset));
    } catch (_) {
      return const [];
    }
  }

  static List<HadithBook> _decodeManifest(String raw) {
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return [
        for (final b in json['books'] as List)
          HadithBook.fromJson(b as Map<String, dynamic>),
      ];
    } catch (_) {
      return const [];
    }
  }

  static Map<String, String> _decodeUnpacked(String? raw) {
    if (raw == null) return const {};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, v as String),
      );
    } catch (_) {
      return const {};
    }
  }

  Future<void> _persistUnpacked() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_unpackedKey, jsonEncode(_unpacked));
  }
}
