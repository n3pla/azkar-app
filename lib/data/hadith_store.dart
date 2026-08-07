import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/hadith.dart';

/// Reads a hadith book that has been unpacked to storage. The only place in
/// the app that runs SQL.
///
/// One book is open at a time -- the reader never shows two -- so [open]
/// closes whatever was open before.
class HadithStore {
  Database? _db;
  String? _slug;

  String? get openSlug => _slug;

  static Future<Directory> booksDirectory() async {
    final base = await getApplicationDocumentsDirectory();
    return Directory('${base.path}/hadith').create(recursive: true);
  }

  static Future<File> bookFile(String slug) async =>
      File('${(await booksDirectory()).path}/$slug.db');

  /// Whether the book has been expanded out of the app bundle yet.
  static Future<bool> isUnpacked(String slug) async =>
      (await bookFile(slug)).exists();

  Future<void> open(String slug) async {
    if (_slug == slug && _db != null) return;
    await close();
    final file = await bookFile(slug);
    _db = await openDatabase(file.path, readOnly: true);
    _slug = slug;
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
    _slug = null;
  }

  Database get _open {
    final db = _db;
    if (db == null) throw StateError('No hadith book is open');
    return db;
  }

  Future<List<HadithChapter>> chapters() async => [
    for (final row in await _open.query('chapters', orderBy: 'seq, chapter_id'))
      HadithChapter.fromRow(row),
  ];

  Future<List<HadithSubchapter>> subchapters(int chapterId) async => [
    for (final row in await _open.query(
      'subchapters',
      where: 'chapter_id = ?',
      whereArgs: [chapterId],
      orderBy: 'seq, subchapter_id',
    ))
      HadithSubchapter.fromRow(row),
  ];

  Future<List<Hadith>> hadiths(int subchapterId) async => [
    for (final row in await _open.query(
      'hadith',
      where: 'subchapter_id = ?',
      whereArgs: [subchapterId],
      orderBy: 'seq, hadith_id',
    ))
      Hadith.fromRow(row),
  ];

  /// Every hadith of a whole kitab, in reading order -- what the continuous
  /// chapter view scrolls through, with a bab heading emitted wherever
  /// `subchapterId` changes.
  ///
  // ponytail: the pack's index is on (subchapter_id, seq), so this is a scan
  // of the chapter's rows. Measured at ~40 ms on the largest kitab of Musnad
  // Ahmad; add a (chapter_id, seq) index in tool/build_hadith_books.py if a
  // slower device disagrees.
  Future<List<Hadith>> chapterHadiths(int chapterId) async => [
    for (final row in await _open.query(
      'hadith',
      where: 'chapter_id = ?',
      whereArgs: [chapterId],
      orderBy: 'seq, hadith_id',
    ))
      Hadith.fromRow(row),
  ];

  /// Substring search across the book's English and Arabic text.
  // ponytail: full scan, no index. Books run to 40k rows; if that drags, build
  // an FTS5 table in tool/build_hadith_books.py rather than indexing at runtime.
  Future<List<Hadith>> search(String query, {int limit = 60}) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final like = '%${q.replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
    return [
      for (final row in await _open.query(
        'hadith',
        where: r"english LIKE ? ESCAPE '\' OR arabic LIKE ? ESCAPE '\' "
            'OR number = ?',
        whereArgs: [like, like, q],
        orderBy: 'seq, hadith_id',
        limit: limit,
      ))
        Hadith.fromRow(row),
    ];
  }

  /// Explanations for a hadith. Joins on `hadith_number`, *not* the displayed
  /// `number` -- they differ in several collections.
  Future<List<Wazaha>> wazahat(String hadithNumber) async {
    if (hadithNumber.isEmpty) return const [];
    return [
      for (final row in await _open.query(
        'wazahat',
        where: 'hadith_number = ?',
        whereArgs: [hadithNumber],
      ))
        Wazaha.fromRow(row),
    ];
  }
}
