import 'package:flutter/material.dart';

/// Telegram's `themeParams` — a flat set of hex colors describing the host
/// client's current theme. Kept as plain data (not a JS type) so it's usable
/// from platform-agnostic code like [AppTheme].
class TelegramThemeParams {
  final String? backgroundColorHex;
  final String? textColorHex;
  final String? hintColorHex;
  final String? linkColorHex;
  final String? buttonColorHex;
  final String? buttonTextColorHex;
  final String? secondaryBackgroundColorHex;

  const TelegramThemeParams({
    this.backgroundColorHex,
    this.textColorHex,
    this.hintColorHex,
    this.linkColorHex,
    this.buttonColorHex,
    this.buttonTextColorHex,
    this.secondaryBackgroundColorHex,
  });

  Color? get backgroundColor => _parseHex(backgroundColorHex);
  Color? get textColor => _parseHex(textColorHex);
  Color? get hintColor => _parseHex(hintColorHex);
  Color? get linkColor => _parseHex(linkColorHex);
  Color? get buttonColor => _parseHex(buttonColorHex);
  Color? get buttonTextColor => _parseHex(buttonTextColorHex);
  Color? get secondaryBackgroundColor => _parseHex(secondaryBackgroundColorHex);

  static Color? _parseHex(String? hex) {
    if (hex == null || hex.isEmpty) return null;
    final cleaned = hex.startsWith('#') ? hex.substring(1) : hex;
    final value = int.tryParse(cleaned, radix: 16);
    if (value == null) return null;
    return Color(0xFF000000 | value);
  }
}

/// Parsed from Telegram's `initDataUnsafe.user`. Informational only — this
/// is NOT a verified identity (no backend exists yet to check `initData`'s
/// hash), so treat it as display personalization, never as an auth boundary.
class TelegramUser {
  final int id;
  final String firstName;
  final String? lastName;
  final String? username;
  final String? languageCode;

  const TelegramUser({
    required this.id,
    required this.firstName,
    this.lastName,
    this.username,
    this.languageCode,
  });
}
