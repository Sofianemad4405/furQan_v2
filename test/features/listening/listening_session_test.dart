import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/features/listening/data/datasources/reciters_data_source.dart';
import 'package:furqan/features/listening/domain/entities/moshaf.dart';
import 'package:furqan/features/listening/domain/entities/reciter.dart';
import 'package:furqan/features/listening/presentation/screens/listening_session.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../localized_app.dart';

class _Surahs extends Fake implements GetAllSurahMetaUseCase {
  @override
  Future<List<SurahMeta>> call() async => [];
}

class _Player extends Fake implements AudioPlayer {
  final states = StreamController<PlayerState>.broadcast();
  final positions = StreamController<Duration>.broadcast();
  final durations = StreamController<Duration?>.broadcast();
  final events = StreamController<PlaybackEvent>.broadcast();
  @override
  Stream<PlayerState> get playerStateStream => states.stream;
  @override
  Stream<Duration> get positionStream => positions.stream;
  @override
  Stream<Duration?> get durationStream => durations.stream;
  @override
  Stream<PlaybackEvent> get playbackEventStream => events.stream;
  @override
  bool get playing => true;
  @override
  Duration get position => const Duration(seconds: 60);
}

class _Audio extends AudioCubit {
  @override
  final _Player player = _Player();
  _Audio() {
    emit(
      const AudioState(
        currentSurahNumber: 1,
        hasAudio: true,
        reciterId: 1,
        isPlaying: true,
      ),
    );
  }
}

class _Reciters extends RecitersDataSource {
  @override
  Future<Reciter?> getReciterById(int id) async => Reciter(
    id: id,
    name: 'Test',
    nameAr: 'Test',
    letter: 'T',
    letterAr: 'T',
    date: DateTime(2020),
    moshafList: const [],
  );
}

void main() {
  const recording = Moshaf(
    id: 1,
    name: 'Test',
    nameAr: 'Test',
    server: 'https://example.invalid/',
    surahTotal: 1,
    moshafType: 1,
    availableSurahs: ['001'],
  );

  testWidgets('closing during initial audio lookup skips preference reads', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await EasyLocalization.ensureInitialized();
    final audio = _Audio();
    addTearDown(audio.close);
    sl.registerSingleton(Prefs(prefs));
    sl.registerSingleton<GetAllSurahMetaUseCase>(_Surahs());
    sl.registerSingleton(ResumeJourneyService(prefs));
    addTearDown(sl.reset);

    final directory = Completer<String?>();
    var lookups = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) {
        lookups++;
        return directory.future;
      },
    );
    await tester.binding.setSurfaceSize(const Size(640, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      localizedApp(
        BlocProvider<AudioCubit>.value(
          value: audio,
          child: ListeningSessionScreen(
            surahNumber: 1,
            surahName: 'First',
            surahNameArabic: 'الفاتحة',
            revelationPlace: 'Mecca',
            totalAyahs: 7,
            initialReciter: await _Reciters().getReciterById(1),
            initialMoshaf: recording,
          ),
        ),
      ),
    );
    for (var i = 0; i < 5 && lookups == 0; i++) {
      await tester.pump();
    }
    expect(lookups, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    directory.complete(null);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  for (final language in ['ar', 'en']) {
    testWidgets(
      '$language listening preserves label direction and resume without extra writers or leaked listeners',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        await EasyLocalization.ensureInitialized();
        final audio = _Audio();
        final player = audio.player;
        final resume = ResumeJourneyService(prefs);
        sl.registerSingleton(Prefs(prefs));
        sl.registerSingleton<GetAllSurahMetaUseCase>(_Surahs());
        sl.registerSingleton<RecitersDataSource>(_Reciters());
        sl.registerSingleton(resume);
        var extraWriters = 0;
        sl.registerFactory<UserProgressCubit>(() {
          extraWriters++;
          throw StateError(
            'Only the global audio player should record listening time',
          );
        });
        addTearDown(() async {
          await sl.reset();
          await audio.close();
        });
        await tester.binding.setSurfaceSize(const Size(640, 1000));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          localizedApp(
            BlocProvider<AudioCubit>.value(
              value: audio,
              child: const ListeningSessionScreen(
                surahNumber: 1,
                surahName: "An-Nisaa'",
                surahNameArabic: 'النساء',
                revelationPlace: 'Mecca',
                totalAyahs: 7,
                shouldContinueSession: true,
              ),
            ),
            language: language,
          ),
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump();
        }
        expect(
          tester.widget<Text>(find.text("An-Nisaa'")).textDirection,
          TextDirection.ltr,
        );
        for (final sign in ['+', '-']) {
          final label = find.text(language == 'ar' ? '$sign٥ ث' : '${sign}5s');
          expect(tester.widget<Text>(label).textDirection, TextDirection.ltr);
        }
        final edit = find.byIcon(Icons.edit);
        final initial = find.text('T');
        expect(tester.getRect(initial).overlaps(tester.getRect(edit)), isFalse);
        expect(player.states.hasListener, isTrue);
        expect(player.positions.hasListener, isFalse);
        expect(player.durations.hasListener, isFalse);
        player.states.add(PlayerState(true, ProcessingState.ready));
        await tester.pump();
        await tester.pump(const Duration(minutes: 1));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        final retained = [
          player.states,
          player.positions,
          player.durations,
          player.events,
        ].where((s) => s.hasListener).length;
        debugPrint(
          'extra writers $extraWriters retained $retained resume ${resume.listeningPositionMs}',
        );
        expect(resume.listeningPositionMs, 60000);
        expect(extraWriters, 0);
        expect(retained, 0);
      },
    );
  }
}
