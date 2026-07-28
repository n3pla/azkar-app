class Dhikr {
  final String id;
  final String arabic;
  final String transliteration;
  // Keyed by language code (e.g. "en", "ru"). Always has at least "en".
  final Map<String, String> translation;
  final int repeatCount;
  final String? audioUrl;
  final String? hadithText;
  final Map<String, String>? virtue;
  final Map<String, String>? sourceCitation;

  const Dhikr({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.repeatCount,
    this.audioUrl,
    this.hadithText,
    this.virtue,
    this.sourceCitation,
  });

  String translationFor(String languageCode) =>
      translation[languageCode] ?? translation['en'] ?? '';

  String? virtueFor(String languageCode) =>
      virtue?[languageCode] ?? virtue?['en'];

  String? sourceCitationFor(String languageCode) =>
      sourceCitation?[languageCode] ?? sourceCitation?['en'];

  static Map<String, String> _stringMap(dynamic json) =>
      (json as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, value as String),
      );

  factory Dhikr.fromJson(Map<String, dynamic> json) {
    return Dhikr(
      id: json['id'] as String,
      arabic: json['arabic'] as String,
      transliteration: json['transliteration'] as String,
      translation: _stringMap(json['translation']),
      repeatCount: json['repeatCount'] as int,
      audioUrl: json['audioUrl'] as String?,
      hadithText: json['hadithText'] as String?,
      virtue: json['virtue'] == null ? null : _stringMap(json['virtue']),
      sourceCitation: json['sourceCitation'] == null
          ? null
          : _stringMap(json['sourceCitation']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'arabic': arabic,
    'transliteration': transliteration,
    'translation': translation,
    'repeatCount': repeatCount,
    if (audioUrl != null) 'audioUrl': audioUrl,
    if (hadithText != null) 'hadithText': hadithText,
    if (virtue != null) 'virtue': virtue,
    if (sourceCitation != null) 'sourceCitation': sourceCitation,
  };
}

class AzkarCategory {
  final String id;
  final String title;
  final List<Dhikr> items;

  const AzkarCategory({
    required this.id,
    required this.title,
    required this.items,
  });

  factory AzkarCategory.fromJson(Map<String, dynamic> json) {
    return AzkarCategory(
      id: json['id'] as String,
      title: json['title'] as String,
      items: (json['items'] as List<dynamic>)
          .map((item) => Dhikr.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'items': items.map((item) => item.toJson()).toList(),
  };
}
