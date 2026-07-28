// One-off content import script (not part of the app itself).
// Converts the MIT-licensed Seen-Arabic/Morning-And-Evening-Adhkar-DB en.json
// into this app's AzkarCategory/Dhikr JSON schema, split into morning/evening
// category files under assets/azkar/, and merges in the Russian translations
// maintained in tool/ru_translations.json (see assets/azkar/SOURCES.md for
// how those were produced and their review status).
//
// Run with: dart run tool/import_adhkar.dart
import 'dart:convert';
import 'dart:io';

void main() {
  final sourceFile = File(r'C:\src\adhkar-source\en.json');
  final source = jsonDecode(sourceFile.readAsStringSync()) as List<dynamic>;

  final arSourceFile = File(r'C:\src\adhkar-source\ar.json');
  final arSource = jsonDecode(arSourceFile.readAsStringSync()) as List<dynamic>;
  final arByOrder = <int, Map<String, dynamic>>{
    for (final raw in arSource) (raw as Map<String, dynamic>)['order'] as int: raw,
  };

  final ruFile = File(r'tool\ru_translations.json');
  final ruTranslations =
      jsonDecode(ruFile.readAsStringSync()) as Map<String, dynamic>;

  final morningItems = <Map<String, dynamic>>[];
  final eveningItems = <Map<String, dynamic>>[];

  for (final raw in source) {
    final entry = raw as Map<String, dynamic>;
    final type = entry['type'] as int; // 0 = both, 1 = morning, 2 = evening
    final id = 'adhkar_${entry['order']}';
    final audioUrl = entry['audio'] as String?;
    final hadithText = entry['hadith_text'] as String?;
    final virtueEn = entry['fadl'] as String?;
    final sourceCitationEn = entry['source'] as String?;
    final ru = ruTranslations[id] as Map<String, dynamic>?;
    final arEntry = arByOrder[entry['order'] as int];
    final virtueAr = arEntry?['fadl'] as String?;
    final sourceCitationAr = arEntry?['source'] as String?;

    final translation = {
      'en': entry['translation'],
      'ru': ?ru?['translation'],
    };
    final virtue = (virtueEn == null || virtueEn.isEmpty)
        ? null
        : {
            'en': virtueEn,
            'ru': ?ru?['virtue'],
            'ar': ?(virtueAr != null && virtueAr.isNotEmpty ? virtueAr : null),
          };
    final sourceCitation = (sourceCitationEn == null || sourceCitationEn.isEmpty)
        ? null
        : {
            'en': sourceCitationEn,
            'ru': ?ru?['sourceCitation'],
            'ar': ?(sourceCitationAr != null && sourceCitationAr.isNotEmpty
                ? sourceCitationAr
                : null),
          };

    final dhikr = {
      'id': id,
      'arabic': entry['content'],
      'transliteration': entry['transliteration'],
      'translation': translation,
      'repeatCount': entry['count'],
      'audioUrl': ?(audioUrl != null && audioUrl.isNotEmpty ? audioUrl : null),
      'hadithText': ?(hadithText != null && hadithText.isNotEmpty
          ? hadithText
          : null),
      'virtue': ?virtue,
      'sourceCitation': ?sourceCitation,
    };

    if (type == 0 || type == 1) morningItems.add(dhikr);
    if (type == 0 || type == 2) eveningItems.add(dhikr);
  }

  final morningCategory = {
    'id': 'morning',
    'title': 'Morning Azkar',
    'items': morningItems,
  };
  final eveningCategory = {
    'id': 'evening',
    'title': 'Evening Azkar',
    'items': eveningItems,
  };

  const encoder = JsonEncoder.withIndent('  ');
  File(
    r'assets\azkar\morning.json',
  ).writeAsStringSync(encoder.convert(morningCategory));
  File(
    r'assets\azkar\evening.json',
  ).writeAsStringSync(encoder.convert(eveningCategory));

  stdout.writeln(
    'Wrote ${morningItems.length} morning items, ${eveningItems.length} evening items.',
  );
}
