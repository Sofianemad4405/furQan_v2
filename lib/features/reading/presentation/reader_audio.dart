import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/core/quran/surah_catalog.dart';

import '../domain/entities/local_reciter_info.dart';
import 'verse_playback.dart';
import 'widgets/reciter_selection_sheet.dart';

/// Scope verse playback to the reader route and create it only on first listen.
mixin ReaderAudio<T extends StatefulWidget> on State<T> {
  VersePlayback? _playback;
  VerseSelection? get audioHighlight => _playback?.highlight;

  void updateAudioHighlight(VerseSelection? verse);

  void _changed() {
    if (!mounted) return;
    setState(() => updateAudioHighlight(audioHighlight));
  }

  Future<void> playVerse(int surah, int verse, LocalReciterInfo reciter) async {
    if (!mounted) return;
    final playback = _playback ??= context.read<VersePlayback Function()>()()
      ..addListener(_changed)
      ..onFailure = () {
        if (mounted) {
          SnackBarHelper.showSnackBarOnce(context, 'errors_audio_play'.tr());
        }
      };
    await playback.play(surah, verse, reciter);
  }

  Future<void> listenToVerse(int surah, int verse) async {
    final reciter = await getOrSelectReciter(context);
    if (mounted && reciter != null) await playVerse(surah, verse, reciter);
  }

  Widget versePlayerBar(Color background, Color foreground) {
    final playback = _playback;
    if (playback?.selection == null) return const SizedBox.shrink();
    return _VersePlayerBar(playback!, background, foreground);
  }

  @override
  void dispose() {
    _playback?.dispose();
    super.dispose();
  }
}

class _VersePlayerBar extends StatelessWidget {
  const _VersePlayerBar(this.player, this.background, this.foreground);

  final VersePlayback player;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final selection = player.selection;
    if (selection == null) return const SizedBox.shrink();
    final (:surah, :ayah, :reciter) = selection;
    final arabic = context.locale.languageCode == 'ar';
    final name = arabic
        ? getSurahNameArabic(surah)
        : getSurahNameEnglish(surah);
    return Material(
      color: background,
      child: IconTheme(
        data: IconThemeData(color: foreground),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              dense: true,
              title: Text(
                '$name · ${'reading_ayah'.tr()} ${localizeNumber(ayah, context)}',
                style: TextStyle(color: foreground),
              ),
              subtitle: Text(
                arabic ? reciter.nameAr : reciter.nameEn,
                style: TextStyle(color: foreground.withValues(alpha: 0.8)),
              ),
              trailing: TextButton(
                onPressed: () async {
                  final next = await showReciterSelectionSheet(context);
                  if (next != null && context.mounted) {
                    await player.replay(next);
                  }
                },
                child: Text(arabic ? 'تغيير' : 'Change'),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  tooltip: 'reading_previous'.tr(),
                  onPressed: () => player.move(forward: false),
                  icon: const Icon(Icons.skip_previous_rounded),
                ),
                IconButton(
                  tooltip: player.playing
                      ? (arabic ? 'إيقاف مؤقت' : 'Pause')
                      : (arabic ? 'تشغيل' : 'Play'),
                  onPressed: player.toggle,
                  icon: Icon(
                    player.playing
                        ? Icons.pause_circle_filled
                        : Icons.play_circle_fill,
                    color: context.furqan.accentText,
                    size: 30,
                  ),
                ),
                IconButton(
                  tooltip: 'reading_next'.tr(),
                  onPressed: () => player.move(forward: true),
                  icon: const Icon(Icons.skip_next_rounded),
                ),
                IconButton(
                  tooltip: arabic ? 'إعادة' : 'Replay',
                  onPressed: player.replay,
                  icon: const Icon(Icons.replay_rounded),
                ),
                IconButton(
                  tooltip: 'common_close'.tr(),
                  onPressed: player.dismiss,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
