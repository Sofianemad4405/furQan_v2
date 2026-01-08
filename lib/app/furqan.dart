import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/app/root_page.dart';
import 'package:furqan/core/dumb/landing/presentation/landing.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/themes/theme_system.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';

import 'package:furqan/core/dumb/splash/presentation/splash.dart';

class Furqan extends StatefulWidget {
  const Furqan({super.key, required this.isLoggedIn});
  final bool isLoggedIn;

  @override
  State<Furqan> createState() => _FurqanState();
}

class _FurqanState extends State<Furqan> {
  bool _showSplash = true;
  bool _showLanding = false;

  @override
  void initState() {
    super.initState();
    _checkLanding();
    context.read<ThemeCubit>().init();
  }

  void _checkLanding() {
    _showLanding = true; // Force for testing
  }

  void _handleLandingComplete() {
    setState(() {
      _showLanding = false;
      _showSplash =
          true; // Show splash again as requested? "navigate him to the splash and then the app"
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, localeState) {
        return BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeState) {
            final lang = localeState.languageCode;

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
                    : const RootPage(),
              ),
            );
          },
        );
      },
    );
  }
}
