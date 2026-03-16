import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:furqan/app/root_page.dart';
import 'package:furqan/features/landing/presentation/landing.dart';
import 'package:furqan/features/setup/presentation/screens/first_time_setup_screen.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/themes/theme_system.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';

import '../features/splash/presentation/splash.dart';

import 'package:furqan/core/services/deep_link_service.dart';

// import 'package:furqan/features/splash/presentation/splash.dart';

class Furqan extends StatefulWidget {
  const Furqan({super.key});

  @override
  State<Furqan> createState() => _FurqanState();
}

class _FurqanState extends State<Furqan> {
  bool _showSplash = true;
  bool _showLanding = false;
  bool _showSetup = false;

  @override
  void initState() {
    super.initState();
    _checkScreenFlow();
    context.read<ThemeCubit>().init();

    // Initialize DeepLinkService after UI is built so navigation context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeepLinkService().init();
    });
  }

  void _checkScreenFlow() {
    final prefs = sl<Prefs>();
    _showLanding = !prefs.isLandingShown;
    // Show setup only if landing was shown, data not initialized, AND setup screen not shown before
    _showSetup =
        prefs.isLandingShown &&
        !prefs.isDataInitialized &&
        !prefs.isSetupScreenShown;
  }

  void _handleLandingComplete() {
    final prefs = sl<Prefs>();
    prefs.saveLandingShown(true);
    setState(() {
      _showLanding = false;
      // After landing, show setup screen for first-time data loading only if not shown before
      _showSetup = !prefs.isDataInitialized && !prefs.isSetupScreenShown;
      if (!_showSetup) {
        _showSplash = true;
      }
    });
  }

  void _handleSetupComplete() {
    final prefs = sl<Prefs>();
    prefs.saveSetupScreenShown(true);
    setState(() {
      _showSetup = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, localeState) {
        return BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeState) {
            final lang = localeState.languageCode;

            return ScreenUtilInit(
              // qcf_quran package design size — must match for correct font scaling
              designSize: const Size(392.72727272727275, 800.7272727272727),
              minTextAdapt: true,
              builder: (context, child) {
                return AnimatedTheme(
                  data: themeState == ThemeMode.dark
                      ? QuranAppTheme.darkTheme(lang)
                      : QuranAppTheme.lightTheme(lang),
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  child: GetMaterialApp(
                    localizationsDelegates: context.localizationDelegates,
                    supportedLocales: context.supportedLocales,
                    locale: localeState,
                    debugShowCheckedModeBanner: false,
                    theme: QuranAppTheme.lightTheme(lang),
                    darkTheme: QuranAppTheme.darkTheme(lang),
                    themeMode: themeState,
                    home: _showSplash
                        ? SplashScreen(
                            onComplete: () {
                              setState(() {
                                _showSplash = false;
                              });
                            },
                          )
                        : _showLanding
                        ? LandingPage(
                            onNext: _handleLandingComplete,
                            onThemeChanged: (isDark) {
                              context.read<ThemeCubit>().changeTheme(
                                isDark ? "dark" : "light",
                              );
                            },
                          )
                        : _showSetup
                        ? FirstTimeSetupScreen(
                            onComplete: _handleSetupComplete,
                          )
                        : const RootPage(),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
