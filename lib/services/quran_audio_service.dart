import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../models/quran.dart';
import 'qul_recitation_service.dart';

/// Ayah-by-ayah Quran recitation playback. Separate from [AudioService]
/// (used for single-shot dhikr audio) because reading a surah needs
/// sequential auto-advance across a whole chapter's ayahs, which the
/// single-item dhikr player was never built for.
///
/// Audio URLs and word timings both come from the [AyahRecitation] map the
/// reader passes in, so this class never knows which reciter is selected.
class QuranAudioService extends ChangeNotifier {
  /// Two players, alternating: while one recites, the other has the next
  /// ayah's URL already set, so the boundary costs a resume instead of a
  /// fresh network round trip. Every ayah is a separate remote mp3, so with a
  /// single player the whole DNS/TCP/HTTP/prepare cost lands in the silence
  /// between ayahs.
  ///
  // ponytail: preload, not a true gapless pipeline. audioplayers has no
  // playlist source and the platform decides how much setSourceUrl buffers.
  // If the residual boundary click still matters, migrate to just_audio +
  // ConcatenatingAudioSource (rewrites this class and the position stream).
  final List<AudioPlayer> _players = [AudioPlayer(), AudioPlayer()];
  int _active = 0;

  AudioPlayer get _player => _players[_active];
  AudioPlayer get _idle => _players[1 - _active];

  /// Set once the idle player holds the ayah after [_currentIndex].
  bool _preloaded = false;

  List<Ayah> _playlist = const [];
  Map<String, AyahRecitation> _recitation = const {};
  int _currentIndex = -1;

  /// The word range being recited right now, or null.
  ///
  /// A [ValueNotifier] rather than [notifyListeners] on purpose: position
  /// events arrive several times a second, and rebuilding the whole ayah list
  /// at that rate would be wasteful. Only the playing card listens.
  final ValueNotifier<WordSegment?> playingSegment = ValueNotifier(null);

  String? get playingVerseKey =>
      _currentIndex >= 0 && _currentIndex < _playlist.length
      ? _playlist[_currentIndex].verseKey
      : null;

  /// How long the reciting ayah has left before its own end. Null until the
  /// platform reports a duration.
  Duration? _currentDuration;

  /// Guards against firing a second preload while one is still in flight.
  bool _preloading = false;

  /// How close to the end of an ayah the next one is loaded.
  ///
  /// Not at the start of playback, which is what used to happen: preparing a
  /// source takes audio focus on Android, and doing that while the previous
  /// ayah is still being recited is what clipped its tail -- reported as the
  /// reciter "getting cut out" between ayahs. Late enough that the two never
  /// overlap for long, early enough that the buffer is ready at the boundary.
  static const _preloadLead = Duration(seconds: 4);

  QuranAudioService() {
    // mixWithOthers, not the default gain: two players alternate here, and the
    // one being prepared must not duck or stop the one reciting.
    unawaited(
      AudioPlayer.global.setAudioContext(
        AudioContextConfig(
          focus: AudioContextConfigFocus.mixWithOthers,
        ).build(),
      ),
    );
    for (final player in _players) {
      player.onDurationChanged.listen((d) {
        if (player == _player) _currentDuration = d;
      });
      // Both players emit events, but only the one actually reciting may
      // drive the index or the highlight -- a preloading player emits a
      // position too, and letting that through would desync the highlight.
      player.onPlayerComplete.listen((_) {
        if (player == _player) _playNext();
      });
      player.onPositionChanged.listen((p) {
        if (player == _player) _onPosition(p);
      });
    }
  }

  void _onPosition(Duration position) {
    final key = playingVerseKey;
    if (key == null) {
      playingSegment.value = null;
      return;
    }
    final segment = _recitation[key]?.segmentAt(position.inMilliseconds);
    if (segment != playingSegment.value) playingSegment.value = segment;

    final duration = _currentDuration;
    if (!_preloaded &&
        !_preloading &&
        duration != null &&
        duration - position <= _preloadLead) {
      unawaited(_preloadNext());
    }
  }

  /// Starts playback at [startIndex] within [ayahs], then auto-advances
  /// through the rest of the list as each ayah finishes.
  Future<void> playFrom(
    List<Ayah> ayahs,
    int startIndex,
    Map<String, AyahRecitation> recitation,
  ) async {
    _playlist = ayahs;
    _recitation = recitation;
    _currentIndex = startIndex;
    await _playCurrent();
  }

  Future<void> togglePlayPause(
    List<Ayah> ayahs,
    int index,
    Map<String, AyahRecitation> recitation,
  ) async {
    if (playingVerseKey == ayahs[index].verseKey) {
      await stop();
      return;
    }
    await playFrom(ayahs, index, recitation);
  }

  Future<void> _playCurrent() async {
    _preloaded = false;
    if (_currentIndex < 0 || _currentIndex >= _playlist.length) {
      await stop();
      return;
    }
    final url = _recitation[_playlist[_currentIndex].verseKey]?.audioUrl;
    if (url == null) {
      await _playNext();
      return;
    }
    playingSegment.value = null;
    _currentDuration = null;
    notifyListeners();
    await _player.stop();
    await _player.play(UrlSource(url));
    // The next ayah is loaded from _onPosition once this one is nearly over,
    // not here -- see _preloadLead.
  }

  Future<void> _playNext() async {
    if (_currentIndex < 0) return;
    _currentIndex++;
    if (_currentIndex >= _playlist.length) {
      await stop();
      return;
    }
    if (!_preloaded) {
      await _playCurrent();
      return;
    }
    _preloaded = false;
    final finished = _player;
    _active = 1 - _active;
    playingSegment.value = null;
    _currentDuration = null;
    notifyListeners();
    await _player.resume();
    await finished.stop();
  }

  /// Points the idle player at the ayah after the current one so the next
  /// boundary is a resume rather than a fetch. Best effort: a failure here
  /// only costs the gap back, so [_playNext] falls through to [_playCurrent].
  Future<void> _preloadNext() async {
    final next = _currentIndex + 1;
    if (next <= 0 || next >= _playlist.length) return;
    final url = _recitation[_playlist[next].verseKey]?.audioUrl;
    if (url == null) return;
    final player = _idle;
    _preloading = true;
    try {
      await player.stop();
      await player.setSourceUrl(url);
    } catch (_) {
      return;
    } finally {
      _preloading = false;
    }
    // Playback may have moved on while the source was loading.
    if (player == _idle && _currentIndex + 1 == next) _preloaded = true;
  }

  Future<void> stop() async {
    _preloaded = false;
    _currentDuration = null;
    for (final player in _players) {
      await player.stop();
    }
    _currentIndex = -1;
    _playlist = const [];
    _recitation = const {};
    playingSegment.value = null;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final player in _players) {
      player.dispose();
    }
    playingSegment.dispose();
    super.dispose();
  }
}
