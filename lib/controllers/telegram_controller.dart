import 'package:flutter/material.dart';

import '../services/telegram/telegram_bridge.dart';
import '../services/telegram/telegram_models.dart';

class TelegramController extends ChangeNotifier {
  final TelegramBridge _bridge = TelegramBridge();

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
