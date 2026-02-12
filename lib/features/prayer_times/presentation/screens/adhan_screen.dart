import 'package:audio_session/audio_session.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/services/adhan_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdhanScreen extends StatefulWidget {
  final String prayerName;
  final String? prayerTime;

  const AdhanScreen({
    super.key,
    required this.prayerName,
    this.prayerTime,
  });

  @override
  State<AdhanScreen> createState() => _AdhanScreenState();
}

class _AdhanScreenState extends State<AdhanScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AdhanService _adhanService = AdhanService();
  bool _isPlaying = false;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeAndPlayAdhan();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _initializeAndPlayAdhan() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Configure audio session so adhan keeps playing when:
      // - Notification shade is opened
      // - Screen turns off
      // - User switches apps
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionMode: AVAudioSessionMode.defaultMode,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          usage: AndroidAudioUsage.alarm,
          flags: AndroidAudioFlags.audibilityEnforced,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        androidWillPauseWhenDucked: false,
      ));

      // Get selected reciter from preferences
      final prefs = await SharedPreferences.getInstance();
      final selectedReciterId =
          prefs.getString('selected_adhan_reciter') ?? 'makkah';

      debugPrint('🔊 Playing adhan for reciter: $selectedReciterId');

      // Load adhan audio: local file first, then URL, then bundled asset
      bool audioLoaded = false;

      if (selectedReciterId == 'makkah') {
        // Use bundled Makkah adhan from assets
        try {
          await _audioPlayer.setAsset('assets/Sounds/athan_makkah.mp3');
          audioLoaded = true;
          debugPrint('✅ Loaded Makkah adhan from assets');
        } catch (e) {
          debugPrint('⚠️ Failed to load Makkah asset: $e');
        }
      } else {
        // Try loading from local storage first
        final path = await _adhanService.getAdhanFilePath(selectedReciterId);
        if (path != null) {
          try {
            await _audioPlayer.setFilePath(path);
            audioLoaded = true;
            debugPrint('✅ Loaded adhan from local file: $path');
          } catch (e) {
            debugPrint('⚠️ Failed to load local file: $e');
          }
        }

        // If not downloaded, try streaming from URL
        if (!audioLoaded) {
          try {
            final reciters = await _adhanService.getReciters();
            final reciter = reciters.firstWhere(
              (r) => r.id == selectedReciterId,
              orElse: () => reciters.first,
            );
            await _audioPlayer.setUrl(reciter.audioUrl);
            audioLoaded = true;
            debugPrint('✅ Streaming adhan from URL: ${reciter.audioUrl}');
          } catch (e) {
            debugPrint('⚠️ Failed to stream from URL: $e');
          }
        }
      }

      // Final fallback to bundled Makkah adhan
      if (!audioLoaded) {
        debugPrint('⚠️ All sources failed, falling back to bundled Makkah');
        await _audioPlayer.setAsset('assets/Sounds/athan_makkah.mp3');
      }

      // Listen to player state changes
      _audioPlayer.playerStateStream.listen((state) {
        if (mounted) {
          setState(() {
            _isPlaying = state.playing;
          });

          // Auto-close screen when adhan completes
          if (state.processingState == ProcessingState.completed) {
            Future.delayed(const Duration(seconds: 1), () {
              if (mounted) {
                Navigator.of(context).pop();
              }
            });
          }
        }
      });

      // Start playing
      await _audioPlayer.play();

      if (mounted) {
        setState(() {
          _isLoading = false;
          _isPlaying = true;
        });
      }
    } catch (e) {
      debugPrint('Error playing adhan: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  Future<void> _stopAdhan() async {
    await _audioPlayer.stop();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  String _getPrayerNameLocalized(String prayerName) {
    final Map<String, String> prayerNameKeys = {
      'Fajr': 'prayer_fajr',
      'Sunrise': 'prayer_sunrise',
      'Dhuhr': 'prayer_dhuhr',
      'Asr': 'prayer_asr',
      'Maghrib': 'prayer_maghrib',
      'Isha': 'prayer_isha',
    };

    final key = prayerNameKeys[prayerName];
    return key != null ? key.tr() : prayerName;
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    return WillPopScope(
      // Prevent accidental dismissal - must use STOP button
      onWillPop: () async => false,
      child: Stack(
        children: [
          const AnimatedBackground(),
          Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    )
                  : _error != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 64,
                                color: Colors.white.withOpacity(0.8),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'common_error'.tr(),
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.white.withOpacity(0.9),
                                  fontFamily: 'IBM Plex Sans Arabic',
                                ),
                              ),
                              const SizedBox(height: 32),
                              ElevatedButton(
                                onPressed: () => Navigator.of(context).pop(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white.withOpacity(0.2),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 16,
                                  ),
                                ),
                                child: Text(
                                  'common_close'.tr(),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Prayer time display
                              if (widget.prayerTime != null)
                                Text(
                                  widget.prayerTime!,
                                  style: TextStyle(
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white.withOpacity(0.9),
                                    fontFamily: 'IBM Plex Sans Arabic',
                                  ),
                                ),
                              const SizedBox(height: 16),

                              // Prayer name
                              Text(
                                _getPrayerNameLocalized(widget.prayerName),
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withOpacity(0.85),
                                  fontFamily: 'IBM Plex Sans Arabic',
                                ),
                              ),

                              const SizedBox(height: 48),

                              // Adhan icon with pulse animation
                              const _PulsingMosqueIcon(),

                              const SizedBox(height: 48),

                              // Playing indicator
                              if (_isPlaying)
                                Text(
                                  isArabic ? 'جاري تشغيل الأذان...' : 'Playing Adhan...',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.white.withOpacity(0.8),
                                    fontFamily: 'IBM Plex Sans Arabic',
                                  ),
                                ),

                              const SizedBox(height: 64),

                              // STOP button
                              ElevatedButton(
                                onPressed: _stopAdhan,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.withOpacity(0.8),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 48,
                                    vertical: 20,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 8,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.stop_circle,
                                      size: 32,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      isArabic ? 'إيقاف' : 'STOP',
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'IBM Plex Sans Arabic',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pulsing mosque icon animation widget
class _PulsingMosqueIcon extends StatefulWidget {
  const _PulsingMosqueIcon();

  @override
  State<_PulsingMosqueIcon> createState() => _PulsingMosqueIconState();
}

class _PulsingMosqueIconState extends State<_PulsingMosqueIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Icon(
            FlutterIslamicIcons.solidMosque,
            size: 120,
            color: Colors.white.withOpacity(0.7),
          ),
        );
      },
    );
  }
}
