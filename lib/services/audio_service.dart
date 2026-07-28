import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioService extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  String? _playingDhikrId;

  String? get playingDhikrId => _playingDhikrId;

  AudioService() {
    _player.onPlayerComplete.listen((_) {
      _playingDhikrId = null;
      notifyListeners();
    });
  }

  Future<void> toggle(String dhikrId, String url) async {
    if (_playingDhikrId == dhikrId) {
      await stop();
      return;
    }
    await _player.stop();
    _playingDhikrId = dhikrId;
    notifyListeners();
    await _player.play(UrlSource(url));
  }

  Future<void> stop() async {
    await _player.stop();
    _playingDhikrId = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
