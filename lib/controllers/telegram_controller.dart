import 'package:flutter/material.dart';

import '../services/telegram/telegram_bridge.dart';
import '../services/telegram/telegram_models.dart';

class TelegramController extends ChangeNotifier {
  final TelegramBridge _bridge = TelegramBridge();

  /// Stable across app rebuilds (unlike a fresh observer created inline in
  /// MaterialApp's build method would be), so its push/pop depth count isn't
  /// reset by an unrelated rebuild (e.g. a theme or locale change).
  late final NavigatorObserver navigatorObserver =
      _TelegramBackButtonObserver(this);

  bool get isInTelegram => _bridge.isAvailable;

  Brightness get brightness =>
      _bridge.colorScheme == 'dark' ? Brightness.dark : Brightness.light;

  TelegramThemeParams? get themeParams => _bridge.themeParams;

  TelegramUser? get user => _bridge.user;

  void init() {
    if (!_bridge.isAvailable) return;
    _bridge.ready();
    _bridge.expand();
    _bridge.onThemeChanged(notifyListeners);
  }

  void showBackButton(VoidCallback onClick) => _bridge.showBackButton(onClick);

  void hideBackButton() => _bridge.hideBackButton();

  @override
  void dispose() {
    _bridge.offThemeChanged();
    _bridge.hideBackButton();
    super.dispose();
  }
}

/// Shows Telegram's native BackButton (top-left chevron in Telegram's own
/// chrome) whenever the app is more than one route deep, matching Telegram
/// Mini App convention -- pushed screens shouldn't rely on the browser's own
/// back button or an in-app AppBar back arrow alone. No-ops outside Telegram
/// since [TelegramController.showBackButton]/[hideBackButton] do nothing
/// there.
class _TelegramBackButtonObserver extends NavigatorObserver {
  final TelegramController _controller;
  int _depth = 0;

  _TelegramBackButtonObserver(this._controller);

  void _sync() {
    if (_depth > 0) {
      _controller.showBackButton(() => navigator?.maybePop());
    } else {
      _controller.hideBackButton();
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) _depth++;
    _sync();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_depth > 0) _depth--;
    _sync();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_depth > 0) _depth--;
    _sync();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _sync();
  }
}
