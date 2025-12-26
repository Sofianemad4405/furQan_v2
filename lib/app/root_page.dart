import 'dart:developer';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/dumb/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/core/dumb/home/presentation/screens/home.dart';
import 'package:furqan/core/dumb/reading/presentation/screens/reading_landing.dart';
import 'package:furqan/core/dumb/settings/presentation/screens/settings.dart';
import 'package:furqan/core/dumb/stats/presentation/cubit/stats_cubit.dart';
import 'package:furqan/core/dumb/stats/presentation/screens/stats.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/features/ai_mode/presentation/screens/ai_entrance_screen.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/widgets/custom_nav_bar.dart';
import 'package:furqan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:furqan/features/home/presentation/widgets/app_bar.dart';
import 'package:furqan/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import '../core/dumb/home/presentation/screens/daily_challenges.dart';

class RootPage extends StatefulWidget {
  final VoidCallback? onLogout;

  const RootPage({super.key, this.onLogout});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int _currentIndex = 0;

  final _navKeys = List.generate(5, (_) => GlobalKey<NavigatorState>());

  void _refresh() => setState(() {});

  Widget _buildOffstageNavigator(int index, Widget child) {
    return Offstage(
      offstage: _currentIndex != index,
      child: Builder(
        builder: (outerContext) {
          // Capture cubits from the parent MultiBlocProvider context
          final homeCubit = outerContext.read<HomeCubit>();
          final statsCubit = outerContext.read<StatsCubit>();
          final settingsCubit = outerContext.read<SettingsCubit>();
          final userProgressCubit = outerContext.read<UserProgressCubit>();

          return Navigator(
            key: _navKeys[index],
            observers: [_RouteObserver(() => _refresh())],
            onGenerateRoute: (settings) {
              return MaterialPageRoute(
                builder: (_) => MultiBlocProvider(
                  providers: [
                    BlocProvider.value(value: homeCubit),
                    BlocProvider.value(value: statsCubit),
                    BlocProvider.value(value: settingsCubit),
                    BlocProvider.value(value: userProgressCubit),
                  ],
                  child: child,
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadUserProgress();
  }

  Future<void> _loadUserProgress() async {
    final homeCubit = sl<HomeCubit>();

    await homeCubit.loadHome();
  }

  Future<void> _handleLogout() async {
    // Call AuthCubit logout
    await context.read<AuthCubit>().logout();

    // Call the parent callback to update UI
    widget.onLogout?.call();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => sl<HomeCubit>()..loadHome()),
        BlocProvider(create: (context) => sl<StatsCubit>()),
        BlocProvider(create: (context) => sl<SettingsCubit>()),
        BlocProvider(create: (context) => sl<UserProgressCubit>()..load()),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, localeState) {
          return Stack(
            children: [
              // Animated background (Shooting stars for dark, Floating particles for light)
              const Positioned.fill(child: AnimatedBackground()),
              // Scaffold on top
              Scaffold(
                backgroundColor: Colors.transparent,
                appBar: _currentIndex == 2
                    ? null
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
                body: IndexedStack(
                  index: _currentIndex,
                  children: [
                    _buildOffstageNavigator(
                      0,
                      HomeLandingScreen(
                        onNavigateToChallenges: () {
                          // Get the current user progress state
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
                            ).then((_) {
                              // Reload home data when returning from daily challenges
                              context.read<HomeCubit>().loadHome();
                            });
                          }
                        },
                      ),
                    ),
                    _buildOffstageNavigator(1, const ReadingLandingScreen()),
                    _buildOffstageNavigator(2, const AiEntranceScreen()),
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
                ),
                floatingActionButtonLocation:
                    FloatingActionButtonLocation.centerFloat,
                floatingActionButton: SizedBox(
                  height: 80,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: GlassBottomNavigation(
                      activeTab: TabType.values[_currentIndex],
                      onTabChange: (TabType tab) {
                        if (_currentIndex == tab.index) {
                          // لو دوست على نفس التاب رجع للرووت
                          _navKeys[tab.index].currentState!.popUntil(
                            (route) => route.isFirst,
                          );
                        } else if (tab.index == 2) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) {
                                return const AiEntranceScreen();
                              },
                            ),
                          );
                        } else {
                          setState(() {
                            _currentIndex = tab.index;
                          });
                        }
                      },
                      currentIndex: _currentIndex,
                    ),
                    // child: CustomBottomNavBar(
                    //   activeTab: TabType.home,
                    //   onTabChange: (TabType p1) {
                    //     setState(() {
                    //       _currentIndex = TabType.values.indexOf(p1);
                    //     });
                    //   },
                    // ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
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
                    color: Colors.black.withOpacity(0.12 * (t)),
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
