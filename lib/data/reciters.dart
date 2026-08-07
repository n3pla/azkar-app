import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// A QUL recitation the user can pick, from `assets/quran/reciters.json`.
///
/// Only recitations that actually carry word-timing segments are listed --
/// `tool/scrape_qul_reciters.py` probes the API and drops the rest, so every
/// entry here supports word highlighting.
class Reciter {
  final int id;
  final String name;

  const Reciter({required this.id, required this.name});
}

Future<List<Reciter>> loadReciters() async {
  try {
    final raw = await rootBundle.loadString('assets/quran/reciters.json');
    return [
      for (final r in jsonDecode(raw) as List)
        Reciter(
          id: (r as Map<String, dynamic>)['id'] as int,
          name: r['name'] as String,
        ),
    ];
  } catch (_) {
    return const [];
  }
}
