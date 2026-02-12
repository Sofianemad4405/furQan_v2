import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/services/adhan_service.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdhanVoiceSelectionScreen extends StatefulWidget {
  const AdhanVoiceSelectionScreen({super.key});

  @override
  State<AdhanVoiceSelectionScreen> createState() =>
      _AdhanVoiceSelectionScreenState();
}

class _AdhanVoiceSelectionScreenState extends State<AdhanVoiceSelectionScreen> {
  final AdhanService _adhanService = AdhanService();
  List<AdhanReciter> _reciters = [];
  String _selectedReciterId = 'makkah'; // Default from prefs
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _playingReciterId;
  bool _isLoading = true;

  // Track download state
  final Set<String> _downloadedReciters = {};
  final Map<String, double> _downloadProgress = {};
  final Set<String> _isDownloading = {};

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
      final prefs = await SharedPreferences.getInstance();
      final selectedId = prefs.getString('selected_adhan_reciter') ?? 'makkah';

      // Check download status for each reciter
      final Set<String> downloaded = {};
      for (final reciter in reciters) {
        if (await _adhanService.isAdhanDownloaded(reciter.id)) {
          downloaded.add(reciter.id);
        }
      }

      // Ensure Makkah is considered downloaded (resource fallback)
      downloaded.add('makkah');

      if (mounted) {
        setState(() {
          _reciters = reciters;
          _selectedReciterId = selectedId;
          _downloadedReciters.addAll(downloaded);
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
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('settings_adhan_voice_title'.tr()),
        content: Text('settings_adhan_set_default'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('common_cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('common_confirm'.tr()),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_adhan_reciter', reciterId);
      setState(() {
        _selectedReciterId = reciterId;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            content: Text(
              'settings_adhan_updated'.tr(),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        );
      }
    }
  }

  Future<void> _playPreview(AdhanReciter reciter) async {
    try {
      // Stop previous audio if playing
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

      // Priority: 1) Local storage (if downloaded), 2) URL stream
      if (reciter.id == 'makkah') {
        // Use bundled asset for Makkah
        await _audioPlayer.setAsset('assets/Sounds/athan_makkah.mp3');
      } else {
        // Check local storage first
        final path = await _adhanService.getAdhanFilePath(reciter.id);
        if (path != null) {
          // Use downloaded file from local storage
          debugPrint('📂 Playing from local storage: $path');
          await _audioPlayer.setFilePath(path);
        } else {
          // Stream from URL if not downloaded
          debugPrint('🌐 Streaming from URL: ${reciter.audioUrl}');
          await _audioPlayer.setUrl(
            reciter.audioUrl,
            headers: {'User-Agent': 'FurQanApp/1.0', 'Accept': '*/*'},
          );
        }
      }

      await _audioPlayer.play();

      _audioPlayer.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          if (mounted) {
            setState(() {
              _playingReciterId = null;
            });
          }
        }
      });
    } catch (e) {
      debugPrint('Error playing adhan preview: $e');
      if (mounted) {
        setState(() {
          _playingReciterId = null;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error playing audio'.tr())));
      }
    }
  }

  Future<void> _downloadAdhan(AdhanReciter reciter) async {
    if (_isDownloading.contains(reciter.id)) return;

    setState(() {
      _isDownloading.add(reciter.id);
      _downloadProgress[reciter.id] = 0.0;
    });

    try {
      await _adhanService.downloadAdhan(reciter, (progress) {
        if (mounted) {
          setState(() {
            _downloadProgress[reciter.id] = progress;
          });
        }
      });

      if (mounted) {
        setState(() {
          _isDownloading.remove(reciter.id);
          _downloadedReciters.add(reciter.id);
          _downloadProgress.remove(reciter.id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(
              'common_download_completed'.tr(),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error downloading adhan: $e');
      if (mounted) {
        setState(() {
          _isDownloading.remove(reciter.id);
          _downloadProgress.remove(reciter.id);
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('common_error'.tr())));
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
              style: const TextStyle(fontFamily: "IBM Plex Sans Arabic"),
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
            actions: [
              TextButton.icon(
                onPressed: () async {
                  await NotificationService().triggerInstantAdhan();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Test Adhan scheduled (5s delay)'),
                        backgroundColor: Colors.blue,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.notification_important, size: 18),
                label: const Text('Test Alert'),
                style: TextButton.styleFrom(
                  foregroundColor: isDark
                      ? const Color(0xFF10B981)
                      : const Color(0xFF059669),
                ),
              ),
            ],
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _reciters.length,
                  itemBuilder: (context, index) {
                    final reciter = _reciters[index];
                    final isSelected = reciter.id == _selectedReciterId;
                    final isPlaying = reciter.id == _playingReciterId;
                    final isDownloaded = _downloadedReciters.contains(
                      reciter.id,
                    );
                    final isDownloading = _isDownloading.contains(reciter.id);
                    final progress = _downloadProgress[reciter.id] ?? 0.0;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1E293B).withValues(alpha: 0.8)
                            : Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF10B981)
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
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                // Play/Stop Button
                                GestureDetector(
                                  onTap: () => _playPreview(reciter),
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: isPlaying
                                          ? const Color(0xFF10B981)
                                          : (isDark
                                                ? Colors.white.withValues(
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
                                const SizedBox(width: 16),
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
                                        const SizedBox(height: 4),
                                        Text(
                                          'common_selected'.tr(),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF10B981),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                // Download/Select Button
                                if (!isDownloaded)
                                  isDownloading
                                      ? SizedBox(
                                          height: 40,
                                          width: 40,
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: CircularProgressIndicator(
                                              value: progress,
                                              strokeWidth: 2,
                                              color: const Color(0xFF10B981),
                                            ),
                                          ),
                                        )
                                      : IconButton(
                                          onPressed: () =>
                                              _downloadAdhan(reciter),
                                          icon: Icon(
                                            Icons.download_rounded,
                                            color: isDark
                                                ? Colors.white70
                                                : Colors.grey.shade600,
                                          ),
                                          tooltip: 'common_download'.tr(),
                                        )
                                else if (!isSelected)
                                  TextButton(
                                    onPressed: () => _selectReciter(reciter.id),
                                    style: TextButton.styleFrom(
                                      backgroundColor: const Color(
                                        0xFF10B981,
                                      ).withValues(alpha: 0.1),
                                      foregroundColor: const Color(0xFF10B981),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: Text('common_select'.tr()),
                                  )
                                else
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: Color(0xFF10B981),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
