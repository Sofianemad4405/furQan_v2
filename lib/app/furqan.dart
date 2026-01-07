import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/app/root_page.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/themes/theme_system.dart';
import 'package:furqan/features/auth/data/models/user_data.dart';
import 'package:furqan/features/auth/presentation/screens/auth_screen.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';

import 'package:furqan/core/dumb/splash/presentation/splash.dart';

class Furqan extends StatefulWidget {
  const Furqan({super.key, required this.isLoggedIn});
  final bool isLoggedIn;

  @override
  State<Furqan> createState() => _FurqanState();
}

class _FurqanState extends State<Furqan> {
  late bool _isLoggedIn;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _isLoggedIn = widget.isLoggedIn;
    context.read<ThemeCubit>().init();
  }

  void _handleLogout() {
    setState(() {
      _isLoggedIn = false;
    });
  }

  void _handleAuthComplete(UserData userData) {
    setState(() {
      _isLoggedIn = true;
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
                    : _isLoggedIn
                    ? RootPage(onLogout: _handleLogout)
                    : AuthScreen(onAuthComplete: _handleAuthComplete),
              ),
            );
          },
        );
      },
    );
  }
}
