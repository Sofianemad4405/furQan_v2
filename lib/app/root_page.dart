import 'dart:developer';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/home/presentation/screens/home.dart';
import 'package:furqan/features/prayer_times/presentation/screens/adhan_screen.dart';
import 'package:furqan/features/reading/presentation/screens/reading_landing.dart';
import 'package:furqan/features/settings/presentation/screens/settings.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/features/stats/presentation/screens/stats.dart';
import 'package:furqan/features/stats/presentation/cubit/stats_cubit.dart';
import 'package:furqan/features/search/presentation/screens/search_landing_screen.dart';
import 'package:furqan/core/widgets/whatsapp_mini_player.dart';
import 'package:furqan/core/widgets/adaptive_navigation.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/widgets/app_bar.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/features/khatmah/presentation/widgets/khatmah_page_viewer.dart';
import 'package:furqan/features/khatmah/presentation/cubit/khatmah_cubit.dart';
import '../features/home/presentation/screens/daily_challenges.dart';

class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int _currentIndex = 0;

  final _navKeys = List.generate(5, (_) => GlobalKey<NavigatorState>());

  void _refresh() => setState(() {});

  Widget _buildOffstageNavigator(int index, Widget child) {
    return Navigator(
      key: _navKeys[index],
      observers: [_RouteObserver(() => _refresh())],
      onGenerateRoute: (settings) {
        // Use PageRouteBuilder with opaque: false to allow the animated background
        // to show through on all child pages
        return PageRouteBuilder(
          opaque: false,
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return child;
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _loadUserProgress();
    _handleNotificationPayload();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        // Load settings to sync profile picture
        context.read<SettingsCubit>().loadSettings();
      }
      // Fonts are now bundled locally - no download needed
    });
  }

  /// Check for notification tap navigation and handle routing
  Future<void> _handleNotificationPayload() async {
    final notificationService = sl<NotificationService>();

    // Delay to ensure widget tree is built
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    final payload = notificationService.consumeNavigationPayload();

    if (payload != null) {
      log('📬 Processing notification payload: $payload');

      if (payload == 'challenges') {
        // Navigate to home tab and scroll to challenges
        setState(() {
          _currentIndex = 0;
        });

        // Wait for home screen to build, then show challenges
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) {
          final homeState = context.read<HomeCubit>().state;
          if (!homeState.isLoading) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return DailyChallengesScreen(
                    onBack: () {
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            );
          }
        }
      } else if (payload.startsWith('khatmah_')) {
        // Navigate to KhatmahPageViewer with page range
        // Payload format: 'khatmah_startPage:endPage' or 'khatmah_daily' or 'khatmah_reminder'
        int? startPage;
        int? endPage;

        final parts = payload.replaceFirst('khatmah_', '').split(':');
        if (parts.length == 2) {
          startPage = int.tryParse(parts[0]);
          endPage = int.tryParse(parts[1]);
        }

        if (startPage != null && endPage != null) {
          // Navigate directly to KhatmahPageViewer with extracted page range
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => KhatmahPageViewer(
                startPage: startPage!,
                endPage: endPage!,
                onCompleted: () {
                  final cubit = context.read<KhatmahCubit>();
                  if (cubit.state is KhatmahActive) {
                    final plan = (cubit.state as KhatmahActive).plan;
                    if (plan.isJuzBased) {
                      cubit.completeCurrentJuzs();
                    } else {
                      cubit.completeToday();
                    }
                  }
                },
              ),
            ),
          );
        } else {
          // Fallback: Navigate to reading tab (khatmah landing)
          setState(() {
            _currentIndex = 1; // Reading tab
          });
        }
      } else if (payload.startsWith('prayer_at_')) {
        // Extract prayer name from payload (e.g., "prayer_at_Fajr")
        final prayerName = payload.replaceFirst('prayer_at_', '');

        // Open Adhan screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return AdhanScreen(prayerName: prayerName);
            },
          ),
        );
      }
    }
  }

  Future<void> _loadUserProgress() async {
    final homeCubit = sl<HomeCubit>();

    await homeCubit.loadHome();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);

    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, localeState) {
        // Build the page content (IndexedStack with all pages)
        final pageContent = IndexedStack(
          index: _currentIndex,
          children: [
            _buildOffstageNavigator(
              0,
              HomeLandingScreen(
                onNavigateToChallenges: () {
                  final homeState = context.read<HomeCubit>().state;
                  if (!homeState.isLoading) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return DailyChallengesScreen(
                            onBack: () {
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
                    );
                  }
                },
              ),
            ),
            _buildOffstageNavigator(1, const ReadingLandingScreen()),
            _buildOffstageNavigator(2, const SearchLandingScreen()),
            _buildOffstageNavigator(3, const StatsPage()),
            _buildOffstageNavigator(
              4,
              SettingsScreen(
                toggleTheme: () {},
                fontSize: 'MEDIUM',
                onFontSizeChanged: (String p1) {},
              ),
            ),
          ],
        );

        return WillPopScope(
          onWillPop: () async {
            if (_currentIndex != 0) {
              setState(() {
                _currentIndex = 0;
              });
              return false;
            }
            return true;
          },
          child: Stack(
            children: [
              // Animated background (Shooting stars for dark, Floating particles for light)
              const Positioned.fill(child: AnimatedBackground()),
              // Main scaffold with adaptive navigation
              Scaffold(
                backgroundColor: Colors.transparent,
                appBar: responsive.isLandscape || responsive.isTablet
                    ? null // No AppBar in landscape/tablet - more space for content
                    : ModernAppBar(
                        title: "FurQan",
                        currentLanguage: localeState.languageCode,
                        onLanguageChanged: (value) {
                          log(value);
                          context.read<LocaleCubit>().changeLocale(
                            context,
                            value,
                          );
                        },
                      ),
                extendBody: true,
                body: AdaptiveNavigation(
                  currentIndex: _currentIndex,
                  onTabChanged: (index) {
                    if (index == 3) {
                      sl<StatsCubit>().loadStats();
                    }
                    if (_currentIndex == index) {
                      _navKeys[index].currentState!.popUntil(
                        (route) => route.isFirst,
                      );
                    } else {
                      setState(() {
                        _currentIndex = index;
                      });
                    }
                  },
                  content: pageContent,
                  // Mini player is handled by AdaptiveNavigation in landscape mode
                  // In portrait mode, it shows at the top
                  miniPlayer: const WhatsAppMiniPlayer(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RouteObserver extends NavigatorObserver {
  final VoidCallback onChange;
  _RouteObserver(this.onChange);

  void _safeNotify() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      onChange();
    });
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    _safeNotify();
    super.didPop(route, previousRoute);
  }

  @override
  void didPush(Route route, Route? previousRoute) {
    _safeNotify();
    super.didPush(route, previousRoute);
  }
}

class AnimatedThemeSwitcher extends StatefulWidget {
  const AnimatedThemeSwitcher({
    super.key,
    required this.isDark,
    required this.onChanged,
    this.width = 64,
    this.height = 36,
    this.duration = const Duration(milliseconds: 300),
  });

  final bool isDark;
  final ValueChanged<bool> onChanged;
  final double width;
  final double height;
  final Duration duration;

  @override
  State<AnimatedThemeSwitcher> createState() => _AnimatedThemeSwitcherState();
}

class _AnimatedThemeSwitcherState extends State<AnimatedThemeSwitcher>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: widget.isDark ? 1.0 : 0.0,
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedThemeSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isDark != widget.isDark) {
      if (widget.isDark) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
      _controller.value = _controller.value.clamp(0.0, 1.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    final newVal = !widget.isDark;
    widget.onChanged(newVal);
  }

  @override
  Widget build(BuildContext context) {
    final double knobSize = widget.height - 8;

    return GestureDetector(
      onTap: _toggle,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = Curves.easeInOut.transform(_controller.value);

            // background color interpolates between light and dark
            final bgColor = Color.lerp(
              Colors.grey.shade300,
              Colors.indigo.shade700,
              t,
            )!.withValues(alpha: .95);

            // knob position
            final alignment = Alignment.lerp(
              Alignment.centerLeft,
              Alignment.centerRight,
              t,
            )!;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(widget.height / 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12 * (t)),
                    blurRadius: 6,
                    offset: Offset(0, 2 * t),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // optional icons behind knob
                  Positioned(
                    left: 8,
                    child: Opacity(
                      opacity: 1 - t,
                      child: Icon(
                        Icons.wb_sunny,
                        size: 16,
                        color: Colors.yellow.shade700,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    child: Opacity(
                      opacity: t,
                      child: const Icon(
                        Icons.nights_stay,
                        size: 16,
                        color: Colors.white70,
                      ),
                    ),
                  ),

                  // moving knob
                  Align(
                    alignment: alignment,
                    child: Container(
                      width: knobSize,
                      height: knobSize,
                      decoration: BoxDecoration(
                        color: Color.lerp(Colors.white, Colors.black, t),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Transform.rotate(
                          angle: lerpDouble(0, 0.35, t)!,
                          child: Icon(
                            widget.isDark
                                ? Icons.nightlight_round
                                : Icons.sunny,
                            size: 16,
                            color: widget.isDark
                                ? Colors.yellow.shade600
                                : Colors.orange,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
