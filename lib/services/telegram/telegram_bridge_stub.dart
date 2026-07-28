import 'telegram_models.dart';

/// No-op implementation used on mobile/desktop builds, where there is no
/// Telegram WebView to talk to. Keeps [TelegramController] platform-agnostic.
class TelegramBridge {
  bool get isAvailable => false;

  void ready() {}

  void expand() {}

  String? get colorScheme => null;

  TelegramThemeParams? get themeParams => null;

  TelegramUser? get user => null;

  void onThemeChanged(void Function() callback) {}

  void offThemeChanged() {}

  void showBackButton(void Function() onClick) {}

  void hideBackButton() {}
}
