import 'dart:async';

import 'package:just_audio/just_audio.dart';

/// Singleton class to manage all audio players in the app.
/// Ensures only ONE audio source plays at any given time.
class GlobalAudioManager {
  static final GlobalAudioManager _instance = GlobalAudioManager._internal();
  factory GlobalAudioManager() => _instance;
  GlobalAudioManager._internal();

  /// Map of registered audio players with their unique IDs
  final Map<String, AudioPlayer> _players = {};

  /// Map of stop callbacks for non-AudioPlayer audio sources (like AudioCubit)
  final Map<String, Future<void> Function()> _stopCallbacks = {};

  /// Register an AudioPlayer with a unique ID
  void registerPlayer(AudioPlayer player, String id) {
    _players[id] = player;
  }

  /// Unregister an AudioPlayer by its ID
  void unregisterPlayer(String id) {
    _players.remove(id);
  }

  /// Register a stop callback for non-AudioPlayer audio sources
  void registerStopCallback(String id, Future<void> Function() callback) {
    _stopCallbacks[id] = callback;
  }

  /// Unregister a stop callback
  void unregisterStopCallback(String id) {
    _stopCallbacks.remove(id);
  }

  void stopAllExcept(String exceptId) => _stopPlayers(exceptId);

  void stopAll() => _stopPlayers(null);

  void _stopPlayers(String? exceptId) {
    // Snapshot before invoking callbacks. A player can unregister itself
    // synchronously, and a slow stop must not delay unrelated players.
    final stops = [
      for (final entry in _players.entries)
        if (entry.key != exceptId) entry.value.stop,
      for (final entry in _stopCallbacks.entries)
        if (entry.key != exceptId) entry.value,
    ];
    for (final stop in stops) {
      unawaited(Future.sync(stop).catchError((Object _) {}));
    }
  }

  /// Check if any audio is currently playing
  bool get isAnyPlaying {
    for (final player in _players.values) {
      if (player.playing) return true;
    }
    return false;
  }
}
