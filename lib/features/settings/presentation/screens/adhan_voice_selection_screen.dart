import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdhanReciter {
  final String id;
  final String nameEn;
  final String nameAr;
  final String audioFile;

  AdhanReciter({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.audioFile,
  });

  factory AdhanReciter.fromJson(Map<String, dynamic> json) {
    return AdhanReciter(
      id: json['id'] as String,
      nameEn: json['name_en'] as String,
      nameAr: json['name_ar'] as String,
      audioFile: json['audio_file'] as String,
    );
  }

  String getName(bool isArabic) => isArabic ? nameAr : nameEn;
}

class AdhanVoiceSelectionScreen extends StatefulWidget {
  const AdhanVoiceSelectionScreen({super.key});

  @override
  State<AdhanVoiceSelectionScreen> createState() =>
      _AdhanVoiceSelectionScreenState();
}

class _AdhanVoiceSelectionScreenState extends State<AdhanVoiceSelectionScreen> {
  List<AdhanReciter> _reciters = [];
  String _selectedReciterId = 'makkah'; // Default
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _playingReciterId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReciters();
    _loadSelectedReciter();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadReciters() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'assets/data/adhan_reciters.json',
      );
      final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
      setState(() {
        _reciters = jsonList
            .map((json) => AdhanReciter.fromJson(json as Map<String, dynamic>))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading adhan reciters: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadSelectedReciter() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedReciterId =
          prefs.getString('selected_adhan_reciter') ?? 'makkah';
    });
  }

  Future<void> _saveSelectedReciter(String reciterId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_adhan_reciter', reciterId);
    setState(() {
      _selectedReciterId = reciterId;
    });
  }

  Future<void> _playPreview(AdhanReciter reciter) async {
    try {
      // Stop previous audio if playing
      if (_playingReciterId != null) {
        await _audioPlayer.stop();
      }

      // If clicking the same reciter, just stop
      if (_playingReciterId == reciter.id) {
        setState(() {
          _playingReciterId = null;
        });
        return;
      }

      // Play new audio
      setState(() {
        _playingReciterId = reciter.id;
      });

      await _audioPlayer.setAsset('assets/Sounds/${reciter.audioFile}');
      await _audioPlayer.play();

      // Listen for completion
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
      setState(() {
        _playingReciterId = null;
      });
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
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    // Subtitle
                    // Container(
                    //   width: double.infinity,
                    //   padding: const EdgeInsets.all(16),
                    //   color: isDark
                    //       ? const Color(0xFF1E293B).withOpacity(0.8)
                    //       : Colors.grey.shade100.withOpacity(0.8),
                    //   child: Text(
                    //     'settings_adhan_voice_subtitle'.tr(),
                    //     style: TextStyle(
                    //       color: isDark
                    //           ? Colors.grey.shade400
                    //           : Colors.grey.shade600,
                    //       fontSize: 14,
                    //     ),
                    //   ),
                    // ),

                    // Reciters list
                    Expanded(
                      child: ListView.builder(
                        itemCount: _reciters.length,
                        itemBuilder: (context, index) {
                          final reciter = _reciters[index];
                          final isSelected = reciter.id == _selectedReciterId;
                          final isPlaying = reciter.id == _playingReciterId;

                          return ListTile(
                            leading: Radio<String>(
                              value: reciter.id,
                              groupValue: _selectedReciterId,
                              onChanged: (value) {
                                if (value != null) {
                                  _saveSelectedReciter(value);
                                }
                              },
                              activeColor: const Color(0xFF059669),
                            ),
                            title: Text(
                              reciter.getName(isArabic),
                              style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            trailing: IconButton(
                              icon: Icon(
                                isPlaying
                                    ? Icons.stop_circle
                                    : Icons.play_circle,
                                color: isPlaying
                                    ? const Color(0xFF059669)
                                    : (isDark
                                          ? Colors.grey.shade400
                                          : Colors.grey.shade600),
                              ),
                              onPressed: () => _playPreview(reciter),
                              tooltip: isPlaying
                                  ? 'settings_adhan_voice_playing'.tr()
                                  : 'settings_adhan_voice_preview'.tr(),
                            ),
                            onTap: () {
                              _saveSelectedReciter(reciter.id);
                            },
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
