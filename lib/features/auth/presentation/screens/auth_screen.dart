import 'dart:math' as math;
import 'dart:ui';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:furqan/app/root_page.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/features/auth/data/models/user_data.dart';
import 'package:furqan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:furqan/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:gap/gap.dart';
import 'package:iconsax/iconsax.dart';

class AuthScreen extends StatefulWidget {
  final Function(UserData) onAuthComplete;

  const AuthScreen({super.key, required this.onAuthComplete});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  bool _isLogin = true;
  bool _showPassword = false;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late AnimationController _sparkleController;
  late AnimationController _floatController;
  late AnimationController _modeTransitionController;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _sparkleController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _floatController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();

    _modeTransitionController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _sparkleController.dispose();
    _floatController.dispose();
    _modeTransitionController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_isLogin) {
      await context.read<AuthCubit>().signInWithEmail(
        email: _emailController.text,
        password: _passwordController.text,
      );
    } else {
      await context.read<AuthCubit>().signUpNewUser(
        email: _emailController.text,
        password: _passwordController.text,
        name: _nameController.text,
      );
    }
  }

  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
    });
    _modeTransitionController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Cosmic Background
          _buildCosmicBackground(isDark),

          // Main Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 40,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    children: [
                      _buildHeader(isDark),
                      const Gap(40),
                      _buildGlassCard(isDark),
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

  Widget _buildCosmicBackground(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF0F172A),
                  const Color(0xFF1E293B),
                  const Color(0xFF0F172A),
                ]
              : [
                  const Color(0xFFECFDF5),
                  const Color(0xFFD1FAE5),
                  const Color(0xFFA7F3D0),
                ],
        ),
      ),
      child: Stack(
        children: [
          // Floating orbs
          ..._buildFloatingOrbs(isDark),
          // Sparkles
          ..._buildSparkles(),
        ],
      ),
    );
  }

  List<Widget> _buildFloatingOrbs(bool isDark) {
    return [
      Positioned(
        top: 100,
        left: -50,
        child: AnimatedBuilder(
          animation: _floatController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(
                0,
                20 * math.sin(_floatController.value * 2 * math.pi),
              ),
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      (isDark
                              ? const Color(0xFF10B981)
                              : const Color(0xFF10B981))
                          .withValues(alpha: 0.2),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      Positioned(
        bottom: 100,
        right: -50,
        child: AnimatedBuilder(
          animation: _floatController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(
                0,
                -20 * math.sin(_floatController.value * 2 * math.pi + math.pi),
              ),
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      (isDark
                              ? const Color(0xFF0EA5E9)
                              : const Color(0xFF0EA5E9))
                          .withValues(alpha: 0.15),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ];
  }

  List<Widget> _buildSparkles() {
    return List.generate(12, (index) {
      return Positioned(
        top: (index * 67.0) % 600 + 50,
        left: (index * 111.0) % 350 + 20,
        child: AnimatedBuilder(
          animation: _sparkleController,
          builder: (context, child) {
            final offset = (index * 0.3) % 1.0;
            final opacity =
                (0.3 +
                        0.7 *
                            math.sin(
                              (_sparkleController.value + offset) * 2 * math.pi,
                            ))
                    .clamp(0.0, 1.0);
            return Opacity(
              opacity: opacity,
              child: Container(
                width: 2 + (index % 3),
                height: 2 + (index % 3),
                decoration: const BoxDecoration(
                  color: Color(0xFF10B981),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Color(0xFF10B981), blurRadius: 4),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildHeader(bool isDark) {
    return Column(
      children: [
        // Logo
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF10B981), Color(0xFF0EA5E9)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10B981).withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'ق',
              style: TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const Gap(20),
        // Title
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF10B981), Color(0xFF0EA5E9)],
          ).createShader(bounds),
          child: const Text(
            'FurQan',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const Gap(8),
        Text(
          'app_subtitle'.tr(),
          style: TextStyle(
            fontSize: 14,
            color: isDark
                ? Colors.white.withValues(alpha: 0.6)
                : Colors.black.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  Widget _buildGlassCard(bool isDark) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.white.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.white.withValues(alpha: 0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
                blurRadius: 30,
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: Column(
            children: [_buildModeTabs(isDark), _buildFormContent(isDark)],
          ),
        ),
      ),
    );
  }

  Widget _buildModeTabs(bool isDark) {
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.black.withValues(alpha: 0.2)
            : Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildModeTab(
              label: 'auth_sign_in'.tr(),
              isActive: _isLogin,
              onTap: () {
                if (!_isLogin) _toggleMode();
              },
              isDark: isDark,
            ),
          ),
          Expanded(
            child: _buildModeTab(
              label: 'auth_sign_up'.tr(),
              isActive: !_isLogin,
              onTap: () {
                if (_isLogin) _toggleMode();
              },
              isDark: isDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: isActive
              ? const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF0EA5E9)],
                )
              : null,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: const Color(0xFF10B981).withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: isActive
                ? Colors.white
                : (isDark
                      ? Colors.white.withValues(alpha: 0.5)
                      : Colors.black.withValues(alpha: 0.5)),
          ),
        ),
      ),
    );
  }

  Widget _buildFormContent(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Social Buttons
            _buildSocialButtons(isDark),
            const Gap(24),

            // Divider
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 1,
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.black.withValues(alpha: 0.1),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'auth_or'.tr(),
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.4)
                          : Colors.black.withValues(alpha: 0.4),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 1,
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.black.withValues(alpha: 0.1),
                  ),
                ),
              ],
            ),
            const Gap(24),

            // Form Fields
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              child: Column(
                children: [
                  if (!_isLogin) ...[
                    _buildGlassInput(
                      controller: _nameController,
                      hint: 'auth_full_name'.tr(),
                      icon: Iconsax.user,
                      isDark: isDark,
                      validator: (value) {
                        if (!_isLogin && (value == null || value.isEmpty)) {
                          return 'auth_enter_name'.tr();
                        }
                        return null;
                      },
                    ),
                    const Gap(16),
                  ],
                  _buildGlassInput(
                    controller: _emailController,
                    hint: 'auth_email'.tr(),
                    icon: Iconsax.sms,
                    isDark: isDark,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'auth_enter_email'.tr();
                      }
                      if (!value.contains('@')) {
                        return 'auth_valid_email'.tr();
                      }
                      return null;
                    },
                  ),
                  const Gap(16),
                  _buildGlassInput(
                    controller: _passwordController,
                    hint: 'auth_password'.tr(),
                    icon: Iconsax.lock,
                    isDark: isDark,
                    obscureText: !_showPassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _showPassword ? Iconsax.eye : Iconsax.eye_slash,
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.5)
                            : Colors.black.withValues(alpha: 0.5),
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _showPassword = !_showPassword),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'auth_enter_password'.tr();
                      }
                      if (value.length < 6) {
                        return 'auth_password_length'.tr();
                      }
                      return null;
                    },
                  ),
                  if (!_isLogin) ...[
                    const Gap(16),
                    _buildGlassInput(
                      controller: _confirmPasswordController,
                      hint: 'auth_confirm_password'.tr(),
                      icon: Iconsax.lock,
                      isDark: isDark,
                      obscureText: !_showPassword,
                      validator: (value) {
                        if (!_isLogin && value != _passwordController.text) {
                          return 'auth_passwords_do_not_match'.tr();
                        }
                        return null;
                      },
                    ),
                  ],
                ],
              ),
            ),

            if (_isLogin) ...[
              const Gap(12),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ResetPasswordScreen(
                          onBackToLogin: () => Navigator.pop(context),
                        ),
                      ),
                    );
                  },
                  child: Text(
                    'auth_forgot_password'.tr(),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF10B981),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],

            const Gap(24),

            // Submit Button
            _buildSubmitButton(isDark),

            const Gap(16),

            // Feature text
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.auto_awesome,
                  color: Color(0xFF10B981),
                  size: 14,
                ),
                const Gap(6),
                Text(
                  'auth_sync_progress'.tr(),
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.4)
                        : Colors.black.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialButtons(bool isDark) {
    return Column(
      children: [
        BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is GoogleAuthSuccess) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const RootPage()),
              );
            } else if (state is GoogleAuthError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.error)));
            }
          },
          builder: (context, state) {
            return _buildSocialButton(
              label: 'Google',
              icon: SvgPicture.asset(
                "assets/svgs/google-svgrepo-com.svg",
                width: 20,
                height: 20,
              ),
              onTap: () => context.read<AuthCubit>().googleSignIn(),
              isLoading: state is GoogleAuthLoading,
              isDark: isDark,
            );
          },
        ),
        const Gap(12),
        BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is FacebookAuthSuccess) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const RootPage()),
              );
            } else if (state is FacebookAuthError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.error)));
            }
          },
          builder: (context, state) {
            return _buildSocialButton(
              label: 'Facebook',
              icon: const Icon(
                Icons.facebook,
                color: Color(0xFF1877F2),
                size: 20,
              ),
              onTap: () => context.read<AuthCubit>().signInWithFacebook(),
              isLoading: state is FacebookAuthLoading,
              isDark: isDark,
            );
          },
        ),
      ],
    );
  }

  Widget _buildSocialButton({
    required String label,
    required Widget icon,
    required VoidCallback onTap,
    required bool isLoading,
    required bool isDark,
  }) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.white.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.1),
          ),
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icon,
                    const Gap(12),
                    Text(
                      'auth_continue_with'.tr(namedArgs: {'provider': label}),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildGlassInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool isDark,
    bool obscureText = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.08),
        ),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        validator: validator,
        style: TextStyle(
          color: isDark ? Colors.white : Colors.black,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: isDark
                ? Colors.white.withValues(alpha: 0.4)
                : Colors.black.withValues(alpha: 0.4),
            fontSize: 14,
          ),
          prefixIcon: Icon(
            icon,
            color: isDark
                ? Colors.white.withValues(alpha: 0.5)
                : Colors.black.withValues(alpha: 0.5),
            size: 20,
          ),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(bool isDark) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is SignInSuccess) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const RootPage()),
          );
        } else if (state is SignUpSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Account created! Please check your email to verify.",
              ),
            ),
          );
          setState(() => _isLogin = true);
        } else if (state is SignInError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.error)));
        } else if (state is SignUpError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.error)));
        }
      },
      builder: (context, state) {
        final isLoading = state is SignInLoading || state is SignUpLoading;
        return InkWell(
          onTap: isLoading ? null : _handleSubmit,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF10B981), Color(0xFF0EA5E9)],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF10B981).withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isLogin
                              ? 'auth_sign_in'.tr()
                              : 'auth_create_account'.tr(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const Gap(8),
                        const Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 20,
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}
