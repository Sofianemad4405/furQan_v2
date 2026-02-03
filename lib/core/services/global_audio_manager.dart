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

  /// Stop all audio players except the one with the given ID
  /// This is FIRE-AND-FORGET - does not block the calling thread
  void stopAllExcept(String exceptId) {
    // Stop all registered AudioPlayers except the one with exceptId
    // Use Future.microtask to avoid blocking
    Future.microtask(() async {
      for (final entry in _players.entries) {
        if (entry.key != exceptId) {
          try {
            await entry.value.stop();
          } catch (e) {
            // Ignore errors when stopping
          }
        }
      }

      // Call all stop callbacks except the one with exceptId
      for (final entry in _stopCallbacks.entries) {
        if (entry.key != exceptId) {
          try {
            await entry.value();
          } catch (e) {
            // Ignore errors when stopping
          }
        }
      }
    });
  }

  /// Stop all audio players - FIRE-AND-FORGET
  void stopAll() {
    Future.microtask(() async {
      for (final player in _players.values) {
        try {
          await player.stop();
        } catch (e) {
          // Ignore errors when stopping
        }
      }

      for (final callback in _stopCallbacks.values) {
        try {
          await callback();
        } catch (e) {
          // Ignore errors when stopping
        }
      }
    });
  }

  /// Check if any audio is currently playing
  bool get isAnyPlaying {
    for (final player in _players.values) {
      if (player.playing) return true;
    }
    return false;
  }
}
