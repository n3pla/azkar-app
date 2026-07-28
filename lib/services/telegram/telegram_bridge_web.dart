// ignore_for_file: non_constant_identifier_names
// JS interop member names below must match Telegram's actual (snake_case)
// property names exactly.

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'telegram_models.dart';

@JS()
extension type _JSTelegramUser._(JSObject _) implements JSObject {
  external int get id;
  external String get first_name;
  external String? get last_name;
  external String? get username;
  external String? get language_code;
}

@JS()
extension type _JSInitDataUnsafe._(JSObject _) implements JSObject {
  external _JSTelegramUser? get user;
}

@JS()
extension type _JSThemeParams._(JSObject _) implements JSObject {
  external String? get bg_color;
  external String? get text_color;
  external String? get hint_color;
  external String? get link_color;
  external String? get button_color;
  external String? get button_text_color;
  external String? get secondary_bg_color;
}

@JS()
extension type _JSBackButton._(JSObject _) implements JSObject {
  external void show();
  external void hide();
  external void onClick(JSFunction callback);
  external void offClick(JSFunction callback);
}

@JS()
extension type _JSTelegramWebApp._(JSObject _) implements JSObject {
  external String get initData;
  external String get colorScheme;
  external _JSInitDataUnsafe? get initDataUnsafe;
  external _JSThemeParams? get themeParams;
  external _JSBackButton get BackButton;
  external void ready();
  external void expand();
  external void onEvent(String eventType, JSFunction callback);
  external void offEvent(String eventType, JSFunction callback);
}

// Looked up defensively via property access (never a bare global reference)
// so this returns null instead of throwing when running outside Telegram,
// e.g. a plain browser tab during local development.
_JSTelegramWebApp? _lookupWebApp() {
  if (!globalContext.has('Telegram')) return null;
  final telegram = globalContext['Telegram'] as JSObject?;
  if (telegram == null || !telegram.has('WebApp')) return null;
  return telegram['WebApp'] as _JSTelegramWebApp?;
}

class TelegramBridge {
  final _JSTelegramWebApp? _webApp = _lookupWebApp();

  // Telegram's own telegram-web-app.js creates a window.Telegram.WebApp
  // shim even when loaded standalone in a plain browser tab (with fallback
  // defaults like colorScheme: 'light'), so object presence alone isn't
  // enough to detect a real Telegram launch. `initData` is only a non-empty,
  // signed string when actually opened from within Telegram.
  bool get isAvailable => (_webApp?.initData ?? '').isNotEmpty;

  void ready() => _webApp?.ready();

  void expand() => _webApp?.expand();

  String? get colorScheme => _webApp?.colorScheme;

  TelegramThemeParams? get themeParams {
    final params = _webApp?.themeParams;
    if (params == null) return null;
    return TelegramThemeParams(
      backgroundColorHex: params.bg_color,
      textColorHex: params.text_color,
      hintColorHex: params.hint_color,
      linkColorHex: params.link_color,
      buttonColorHex: params.button_color,
      buttonTextColorHex: params.button_text_color,
      secondaryBackgroundColorHex: params.secondary_bg_color,
    );
  }

  TelegramUser? get user {
    final jsUser = _webApp?.initDataUnsafe?.user;
    if (jsUser == null) return null;
    return TelegramUser(
      id: jsUser.id,
      firstName: jsUser.first_name,
      lastName: jsUser.last_name,
      username: jsUser.username,
      languageCode: jsUser.language_code,
    );
  }

  JSFunction? _themeChangedJsCallback;

  void onThemeChanged(void Function() callback) {
    offThemeChanged();
    _themeChangedJsCallback = callback.toJS;
    _webApp?.onEvent('themeChanged', _themeChangedJsCallback!);
  }

  void offThemeChanged() {
    final cb = _themeChangedJsCallback;
    if (cb != null) {
      _webApp?.offEvent('themeChanged', cb);
      _themeChangedJsCallback = null;
    }
  }

  JSFunction? _backButtonJsCallback;

  void showBackButton(void Function() onClick) {
    hideBackButton();
    _backButtonJsCallback = onClick.toJS;
    _webApp?.BackButton.onClick(_backButtonJsCallback!);
    _webApp?.BackButton.show();
  }

  void hideBackButton() {
    _webApp?.BackButton.hide();
    final cb = _backButtonJsCallback;
    if (cb != null) {
      _webApp?.BackButton.offClick(cb);
      _backButtonJsCallback = null;
    }
  }
}
