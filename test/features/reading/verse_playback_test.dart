import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/reading/domain/entities/local_reciter_info.dart';
import 'package:furqan/features/reading/presentation/verse_playback.dart';
import 'package:just_audio/just_audio.dart';

class _Player extends Fake implements AudioPlayer {
  final events = StreamController<PlayerState>.broadcast(sync: true);
  final urls = <String>[];
  @override
  Stream<PlayerState> get playerStateStream => events.stream;
  @override
  bool playing = false;
  @override
  ProcessingState processingState = ProcessingState.idle;
  @override
  Future<Duration?> setUrl(
    String url, {
    Map<String, String>? headers,
    Duration? initialPosition,
    bool preload = true,
    dynamic tag,
  }) async {
    urls.add(url);
    processingState = ProcessingState.ready;
    return null;
  }

  @override
  Future<void> play() async {
    playing = true;
    events.add(PlayerState(playing, processingState));
  }

  @override
  Future<void> stop() async {
    playing = false;
  }

  @override
  Future<void> dispose() => events.close();
}

void main() {
  const voice = LocalReciterInfo(
    id: 'voice',
    nameEn: 'Test',
    nameAr: 'تجربة',
    style: '',
    dbFileName: '',
    cdnUrl: '',
  );
  late _Player player;
  late VersePlayback controller;
  late Completer<String?> lookup;
  late Completer<void> started;

  setUp(() {
    player = _Player();
    lookup = Completer();
    started = Completer();
    controller = VersePlayback(
      player: player,
      stopBackgroundAudio: () async {},
      verseCount: (_) => 7,
      resolve: (verse) async {
        if (verse.ayah == 2) {
          started.complete();
          return lookup.future;
        }
        return '${verse.surah}:${verse.ayah}';
      },
    );
  });

  test('a slower lookup cannot replace a later selection', () async {
    final pending = controller.play(1, 2, voice);
    await started.future;
    await controller.play(1, 3, voice);
    lookup.complete('late');
    await pending;
    expect(player.urls, ['1:3']);
    controller.dispose();
  });

  test('disposing mid-load cancels the listener and pending play', () async {
    final pending = controller.play(1, 2, voice);
    await started.future;
    controller.dispose();
    lookup.complete('late');
    await pending;
    expect(player.events.hasListener, isFalse);
    expect(player.urls, isEmpty);
  });

  test(
    'completion clears highlight, replay and navigation cross surah boundaries',
    () async {
      await controller.play(1, 7, voice);
      player.events.add(PlayerState(true, ProcessingState.completed));
      expect(controller.playing, isFalse);
      expect(controller.highlight, isNull);
      await controller.toggle();
      await controller.move(forward: true);
      await controller.move(forward: false);
      expect(player.urls, ['1:7', '1:7', '2:1', '1:7']);
      await controller.dismiss();
      expect(controller.selection, isNull);
      controller.dispose();
    },
  );

  test('missing audio clears playback and reports failure once', () async {
    var errors = 0;
    controller.onFailure = () => errors++;
    await controller.play(1, 1, voice);
    lookup.complete(null);
    await controller.play(1, 2, voice);
    expect(controller.selection, isNull);
    expect(errors, 1);
    controller.dispose();
  });
}
