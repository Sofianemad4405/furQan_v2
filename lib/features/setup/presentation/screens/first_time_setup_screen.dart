import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/hadith/data/services/hadith_init_service.dart';

/// First-time setup screen that shows data loading progress
/// This screen is shown only once when the app is first installed
class FirstTimeSetupScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const FirstTimeSetupScreen({super.key, required this.onComplete});

  @override
  State<FirstTimeSetupScreen> createState() => _FirstTimeSetupScreenState();
}

class _FirstTimeSetupScreenState extends State<FirstTimeSetupScreen>
    with SingleTickerProviderStateMixin {
  double _progress = 0.0;
  String _currentTask = '';
  bool _isComplete = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );
    _animationController.forward();
    _startSetup();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _startSetup() async {
    try {
      // Start loading hadith database
      setState(() {
        _currentTask = 'setup_loading_hadith'.tr();
        _progress = 0.05;
      });

      await HadithInitService.instance.initialize(
        onProgress: (collection, current, total) {
          if (mounted) {
            setState(() {
              // Progress from 5% to 90% during hadith loading
              _progress = 0.05 + (current / total) * 0.85;
              _currentTask = 'setup_loading_hadith'.tr();
            });
          }
        },
      );

      // Final cleanup
      if (mounted) {
        setState(() {
          _currentTask = 'setup_almost_done'.tr();
          _progress = 0.95;
        });
      }

      await Future.delayed(const Duration(milliseconds: 500));

      // Complete
      if (mounted) {
        setState(() {
          _currentTask = 'setup_complete'.tr();
          _progress = 1.0;
          _isComplete = true;
        });
      }

      // Mark as initialized in prefs
      await sl<Prefs>().saveDataInitialized(true);

      // Wait a moment to show completion, then proceed
      await Future.delayed(const Duration(milliseconds: 800));

      if (mounted) {
        widget.onComplete();
      }
    } catch (e) {
      log('❌ Setup error: $e');
      // Even on error, proceed to main app
      if (mounted) {
        widget.onComplete();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          SafeArea(
            child: Center(
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // App Icon/Logo
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: const Color(0xFF059669).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          size: 50,
                          color: Color(0xFF059669),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Title
                      Text(
                        'setup_title'.tr(),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),

                      // Subtitle
                      Text(
                        'setup_subtitle'.tr(),
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                          color: isDark ? Colors.white60 : Colors.grey.shade600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 48),

                      // Progress indicator
                      SizedBox(
                        width: size.width * 0.7,
                        child: Column(
                          children: [
                            // Progress bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: _progress,
                                minHeight: 8,
                                backgroundColor: isDark
                                    ? Colors.white.withValues(alpha: 0.1)
                                    : Colors.grey.shade200,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _isComplete
                                      ? const Color(0xFF059669)
                                      : const Color(0xFF10B981),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Progress percentage
                            Text(
                              '${(_progress * 100).toInt()}%',
                              style:const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF10B981),
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Current task
                            Text(
                              _currentTask,
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                                color: isDark ? Colors.white60 : Colors.grey.shade600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 48),

                      // One-time message
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: isDark ? Colors.white60 : Colors.grey.shade600,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'setup_one_time'.tr(),
                              style: TextStyle(
                                fontSize: 13,
                                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                                color: isDark ? Colors.white60 : Colors.grey.shade600,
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
          ),
        ],
      ),
    );
  }
}
