import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:developer';

import 'package:audio_session/audio_session.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/services/adhan_service.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';
import 'package:just_audio/just_audio.dart';

class AdhanVoiceSelectionScreen extends StatefulWidget {
  const AdhanVoiceSelectionScreen({super.key});

  @override
  State<AdhanVoiceSelectionScreen> createState() =>
      _AdhanVoiceSelectionScreenState();
}

class _AdhanVoiceSelectionScreenState extends State<AdhanVoiceSelectionScreen> {
  late final _adhanService = context.read<AdhanService>();
  List<AdhanReciter> _reciters = [];
  String _selectedReciterId = 'adhan_adhan_mecca';
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _playingReciterId;
  bool _isLoading = true;
  bool _isSendingTest = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final reciters = await _adhanService.getReciters();
      final selectedId = await _adhanService.getSelectedReciterId();

      if (mounted) {
        setState(() {
          _reciters = reciters;
          _selectedReciterId = selectedId;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading adhan data: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _selectReciter(String reciterId) async {
    final alerts = context.read<NotificationService>();
    await _adhanService.setSelectedReciterId(reciterId);
    // Reschedule prayer notifications immediately with the new Adhan voice.

    if (mounted) {
      setState(() {
        _selectedReciterId = reciterId;
      });
    }
    try {
      await alerts.scheduleMultiDayPrayerNotifications();
    } catch (_) {
      if (mounted) SnackBarHelper.showSnackBarOnce(context, 'prayer_alert_update_failed'.tr());
    }
  }

  Future<void> _testNotification() async {
    if (_isSendingTest) return;
    setState(() => _isSendingTest = true);
    try {
      await context.read<NotificationService>().triggerInstantAdhan();
      if (!mounted) return;
      final isArabic = context.locale.languageCode == 'ar';
      SnackBarHelper.showSnackBarOnce(
        context,
        isArabic
            ? 'سيصلك إشعار الأذان خلال 5 ثوانٍ'
            : 'Adhan notification will arrive in 5 seconds',
        backgroundColor: FurqanColors.emerald,
      );
    } catch (e) {
      log('❌ Failed to trigger test adhan: $e');
      if (!mounted) return;
      final isArabic = context.locale.languageCode == 'ar';
      SnackBarHelper.showSnackBarOnce(
        context,
        isArabic
            ? 'تعذّر إرسال إشعار الأذان التجريبي'
            : 'Failed to schedule test Adhan notification',
        backgroundColor: Colors.redAccent,
      );
    } finally {
      if (mounted) {
        setState(() => _isSendingTest = false);
      }
    }
  }

  Future<void> _playPreview(AdhanReciter reciter) async {
    try {
      if (_playingReciterId != null) {
        await _audioPlayer.stop();
        if (_playingReciterId == reciter.id) {
          setState(() {
            _playingReciterId = null;
          });
          return;
        }
      }

      setState(() {
        _playingReciterId = reciter.id;
      });

      // Configure audio session for playback
      final session = await AudioSession.instance;
      await session.configure(
        const AudioSessionConfiguration(
          avAudioSessionCategory: AVAudioSessionCategory.playback,
          avAudioSessionMode: AVAudioSessionMode.defaultMode,
          androidAudioAttributes: AndroidAudioAttributes(
            contentType: AndroidAudioContentType.music,
            usage: AndroidAudioUsage.media,
          ),
        ),
      );

      final rawUri = _adhanService.getRawAdhanUri(reciter.id);
      debugPrint('Playing adhan from raw resource: $rawUri');
      await _audioPlayer.setUrl(rawUri);
      await _audioPlayer.play();

      _audioPlayer.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed && mounted) {
          log("Adhan preview completed");
          setState(() {
            _playingReciterId = null;
          });
        }
      });
    } catch (e) {
      debugPrint('Error playing adhan preview: $e');
      if (mounted) {
        setState(() {
          _playingReciterId = null;
        });
        SnackBarHelper.showSnackBarOnce(context, 'Error playing audio'.tr());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';

    return Stack(
      children: [
        const AnimatedBackground(),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(
              'settings_adhan_voice_title'.tr(),
              style: const TextStyle(fontFamily: FurqanType.arabicFamily),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_rounded,
                color: isDark ? Colors.white : Colors.black,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    // ── Test notification banner ──────────────────────────
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: _isSendingTest ? null : _testNotification,
                          borderRadius: BorderRadius.circular(14),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [FurqanColors.emeraldInk, FurqanColors.emeraldBright],
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (_isSendingTest)
                                    const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  else
                                    const Icon(
                                      Icons.notifications_active_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  const SizedBox(width: 10),
                                  Text(
                                    isArabic
                                        ? 'اختبار إشعار الأذان'
                                        : 'Test Adhan Notification',
                                    style: TextStyle(
                                      fontFamily: isArabic
                                          ? FurqanType.arabicFamily
                                          : 'Ubuntu',
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: FurqanType.body,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      child: Text(
                        isArabic
                            ? 'سيصلك الإشعار مع الأذان المختار خلال 5 ثوانٍ'
                            : 'A real notification with the selected adhan will arrive in 5 sec',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: isArabic
                              ? FurqanType.arabicFamily
                              : 'Ubuntu',
                          fontSize: FurqanType.caption,
                          color: isDark ? Colors.white54 : Colors.black45,
                        ),
                      ),
                    ),
                    const SizedBox(height: FurqanSpace.sm),
                    // ── Reciter list ─────────────────────────────────────
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: _reciters.length,
                        itemBuilder: (context, index) {
                          final reciter = _reciters[index];
                          final isSelected = reciter.id == _selectedReciterId;
                          final isPlaying = reciter.id == _playingReciterId;

                          return GestureDetector(
                            onTap: () => _selectReciter(reciter.id),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(
                                        0xFF1E293B,
                                      ).withValues(alpha: 0.8)
                                    : Colors.white.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(FurqanRadius.lg),
                                border: Border.all(
                                  color: isSelected
                                      ? FurqanColors.emeraldBright
                                      : (isDark
                                            ? Colors.white10
                                            : Colors.grey.shade200),
                                  width: isSelected ? 2 : 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(FurqanSpace.lg),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        GestureDetector(
                                          onTap: () => _playPreview(reciter),
                                          child: Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: isPlaying
                                                  ? FurqanColors.emeraldBright
                                                  : (isDark
                                                        ? Colors.white
                                                              .withValues(
                                                                alpha: 0.1,
                                                              )
                                                        : Colors.grey.shade100),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              isPlaying
                                                  ? Icons.stop_rounded
                                                  : Icons.play_arrow_rounded,
                                              color: isPlaying
                                                  ? Colors.white
                                                  : (isDark
                                                        ? Colors.white70
                                                        : Colors.black87),
                                              size: 24,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: FurqanSpace.lg),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                reciter.getName(isArabic),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                  color: isDark
                                                      ? Colors.white
                                                      : Colors.black87,
                                                ),
                                              ),
                                              if (isSelected) ...[
                                                const SizedBox(height: FurqanSpace.xs),
                                                Text(
                                                  'common_selected'.tr(),
                                                  style: const TextStyle(
                                                    fontSize: FurqanType.caption,
                                                    color: FurqanColors.emeraldBright,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        if (isSelected)
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            color: FurqanColors.emeraldBright,
                                          )
                                        else
                                          Icon(
                                            Icons
                                                .radio_button_unchecked_rounded,
                                            color: isDark
                                                ? Colors.white54
                                                : Colors.grey.shade500,
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
