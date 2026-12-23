import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/features/auth/presentation/cubit/auth_cubit.dart';

/// These app-wide controllers outlive the cleared reader session.
class AccountPreferences extends StatelessWidget {
  const AccountPreferences({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<AuthCubit, AuthState>(
    listenWhen: (_, state) => state is DeleteAccountSuccess,
    listener: (context, _) async {
      context.read<ThemeCubit>().init();
      await context.resetLocale();
      if (context.mounted) {
        context.read<LocaleCubit>().syncLocale(context.locale);
      }
    },
    child: child,
  );
}
