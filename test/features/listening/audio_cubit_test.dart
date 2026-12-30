import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:just_audio/just_audio.dart';

class _Player extends Fake implements AudioPlayer {
  @override
  bool get playing => false;
  @override
  Duration? get duration => null;
  @override
  Future<Duration?> setUrl(
    String url, {
    Map<String, String>? headers,
    Duration? initialPosition,
    bool preload = true,
    dynamic tag,
  }) async => null;
}

class _Handler extends BaseAudioHandler implements QuranAudioHandler {
  @override
  final player = _Player();
  @override
  void Function()? onSkipToNext;
  @override
  void Function()? onSkipToPrevious;
  final started = Completer<void>();
  final artwork = Completer<void>();
  int plays = 0;
  @override
  Future<void> updateMediaInfo({
    required int surahNumber,
    required String surahNameArabic,
    required String surahNameEnglish,
    required String reciterName,
    Duration? duration,
  }) async {
    if (!started.isCompleted) started.complete();
    await artwork.future;
    mediaItem.add(MediaItem(id: reciterName, title: surahNameEnglish));
  }

  @override
  Future<void> play() async {
    plays++;
  }

  @override
  Future<void> stop() async {
    mediaItem.add(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  for (final dismiss in [true, false]) {
    test(
      'late artwork cannot restart audio after ${dismiss ? 'dismiss' : 'reciter change'}',
      () async {
        final handler = _Handler();
        final audio = AudioCubit.withHandler(handler);
        addTearDown(audio.close);
        Future<bool> load(String voice) => audio.loadSurah(
          audioUrl: voice,
          surahNumber: 1,
          surahName: 'First',
          surahNameArabic: 'الفاتحة',
          reciterName: voice,
          autoPlay: true,
        );
        final first = load('A');
        await handler.started.future;
        final second = dismiss ? null : load('B');
        if (dismiss) await audio.dismiss();
        handler.artwork.complete();
        expect(await first, isFalse);
        if (second != null) expect(await second, isTrue);
        expect(handler.plays, dismiss ? 0 : 1);
        expect(handler.mediaItem.value?.id, dismiss ? null : 'B');
        expect(audio.state.audioUrl, dismiss ? null : 'B');
      },
    );
  }
  test(
    'switching sources clears track metadata but keeps Quran resume',
    () async {
      final audio = AudioCubit();
      addTearDown(audio.close);
      final first = audio.loadSurah(
        audioUrl: 'first',
        surahNumber: 1,
        surahName: 'First',
        surahNameArabic: 'الفاتحة',
        reciterName: 'A',
        moshafServer: 'server',
        reciterId: 1,
        moshafId: 2,
      );
      final next = audio.loadAdhkar(
        audioUrl: 'second',
        title: 'Morning',
        category: 'Day',
      );
      expect(audio.state.reciterId, isNull);
      expect(audio.state.moshafId, isNull);
      expect(audio.state.moshafServer, isNull);
      expect(audio.state.lastAudioUrl, 'first');
      await audio.stop();
      expect(audio.state.audioUrl, isNull);
      expect(audio.state.adhkarTitle, isNull);
      expect(audio.state.isLoading, isFalse);
      expect(audio.state.lastAudioUrl, 'first');
      expect(await first, isFalse);
      expect(await next, isFalse);
    },
  );

  test(
    'stopping players tolerates registrations changing during shutdown',
    () async {
      final manager = GlobalAudioManager();
      final blocker = Completer<void>();
      final calls = <String>[];
      manager.registerStopCallback('one', () async {
        calls.add('one');
        await blocker.future;
      });
      manager.registerStopCallback('two', () async {
        calls.add('two');
      });
      addTearDown(() {
        for (final id in ['one', 'two', 'three']) {
          manager.unregisterStopCallback(id);
        }
      });
      manager.stopAll();
      await Future<void>.delayed(Duration.zero);
      manager.unregisterStopCallback('one');
      manager.registerStopCallback('three', () async {
        calls.add('three');
      });
      blocker.complete();
      await Future<void>.delayed(Duration.zero);
      expect(calls, ['one', 'two']);
    },
  );
}
