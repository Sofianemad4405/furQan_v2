import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../domain/entities/local_reciter_info.dart';

typedef VerseSelection = ({int surah, int ayah, LocalReciterInfo reciter});

/// One player per open reader. Superseded lookups must never restart playback.
class VersePlayback extends ChangeNotifier {
  VersePlayback({
    required AudioPlayer player,
    required this.stopBackgroundAudio,
    required this.resolve,
    required this.verseCount,
  }) : _player = player {
    _states = _player.playerStateStream.listen(_onState);
  }

  final AudioPlayer _player;
  final Future<void> Function() stopBackgroundAudio;
  final Future<String?> Function(VerseSelection verse) resolve;
  final int Function(int surah) verseCount;
  late final StreamSubscription<PlayerState> _states;
  int _revision = 0;
  bool _disposed = false;
  VerseSelection? _selection;
  bool _playing = false;
  bool _completed = false;
  VerseSelection? get selection => _selection;
  VerseSelection? get highlight => _completed ? null : _selection;
  bool get playing => _playing;
  VoidCallback? onFailure;

  void _onState(PlayerState state) {
    if (_disposed || _selection == null) return;
    final complete = state.processingState == ProcessingState.completed;
    final playing = state.playing && !complete;
    if (playing == _playing && complete == _completed) return;
    _playing = playing;
    _completed = complete;
    notifyListeners();
  }

  Future<void> play(int surah, int ayah, LocalReciterInfo reciter) async {
    if (_disposed) return;
    final revision = ++_revision;
    final verse = (surah: surah, ayah: ayah, reciter: reciter);
    try {
      await stopBackgroundAudio();
      if (revision != _revision) return;
      await _player.stop();
      if (revision != _revision) return;
      final url = await resolve(verse);
      if (revision != _revision) return;
      if (url == null || url.isEmpty) throw StateError('Missing verse audio');
      await _player.setUrl(url);
      if (revision != _revision) return;
      _selection = verse;
      _completed = false;
      _playing = true;
      notifyListeners();
      await _player.play();
    } catch (error) {
      if (revision == _revision) _fail(error);
    }
  }

  void _fail(Object error) {
    log('Verse playback failed', error: error);
    _selection = null;
    _playing = false;
    notifyListeners();
    onFailure?.call();
  }

  Future<void> toggle() async {
    final current = selection;
    if (current == null || _disposed) return;
    final revision = _revision;
    try {
      if (_completed || _player.processingState == ProcessingState.idle) {
        await replay();
      } else if (_player.playing) {
        await _player.pause();
      } else {
        await _player.play();
      }
    } catch (error) {
      if (revision == _revision) _fail(error);
    }
  }

  Future<void> replay([LocalReciterInfo? reciter]) async {
    final current = selection;
    if (current == null) return;
    await play(current.surah, current.ayah, reciter ?? current.reciter);
  }

  Future<void> move({required bool forward}) async {
    final current = selection;
    if (current == null) return;
    var (surah, ayah) = (current.surah, current.ayah);
    if (forward) {
      if (ayah < verseCount(surah)) {
        ayah++;
      } else if (surah < 114) {
        surah++;
        ayah = 1;
      }
    } else if (ayah > 1) {
      ayah--;
    } else if (surah > 1) {
      surah--;
      ayah = verseCount(surah);
    }
    await play(surah, ayah, current.reciter);
  }

  Future<void> dismiss() async {
    if (_disposed) return;
    final revision = ++_revision;
    _selection = null;
    _playing = false;
    notifyListeners();
    try {
      await _player.stop();
    } catch (error) {
      if (revision == _revision) _fail(error);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    _states.cancel();
    _player.dispose();
    super.dispose();
  }
}
