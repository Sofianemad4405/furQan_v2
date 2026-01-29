// import 'dart:math' as math;
// import 'dart:ui';
// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:furqan/app/root_page.dart';
// import 'package:furqan/core/utils/responsive_ui.dart' hide Gap;
// import 'package:furqan/features/auth/data/models/user_data.dart';
// import 'package:furqan/features/auth/presentation/cubit/auth_cubit.dart';
// import 'package:furqan/features/auth/presentation/screens/reset_password_screen.dart';
// import 'package:gap/gap.dart';
// import 'package:iconsax/iconsax.dart';

// class AuthScreen extends StatefulWidget {
//   final Function(UserData) onAuthComplete;

//   const AuthScreen({super.key, required this.onAuthComplete});

//   @override
//   State<AuthScreen> createState() => _AuthScreenState();
// }

// class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
//   bool _isLogin = true;
//   bool _showPassword = false;

//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _nameController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();

//   late AnimationController _sparkleController;
//   late AnimationController _floatController;
//   late AnimationController _modeTransitionController;

//   @override
//   void initState() {
//     super.initState();
//     _initAnimations();
//   }

//   void _initAnimations() {
//     _sparkleController = AnimationController(
//       duration: const Duration(seconds: 3),
//       vsync: this,
//     )..repeat();

//     _floatController = AnimationController(
//       duration: const Duration(seconds: 4),
//       vsync: this,
//     )..repeat();

//     _modeTransitionController = AnimationController(
//       duration: const Duration(milliseconds: 400),
//       vsync: this,
//     );
//   }

//   @override
//   void dispose() {
//     _sparkleController.dispose();
//     _floatController.dispose();
//     _modeTransitionController.dispose();
//     _emailController.dispose();
//     _passwordController.dispose();
//     _nameController.dispose();
//     _confirmPasswordController.dispose();
//     super.dispose();
//   }

//   // Future<void> _handleSubmit() async {
//   //   if (!_formKey.currentState!.validate()) return;

//   //   if (_isLogin) {
//   //     await context.read<AuthCubit>().signInWithEmail(
//   //       email: _emailController.text,
//   //       password: _passwordController.text,
//   //     );
//   //   } else {
//   //     await context.read<AuthCubit>().signUpNewUser(
//   //       email: _emailController.text,
//   //       password: _passwordController.text,
//   //       name: _nameController.text,
//   //     );
//   //   }
//   // }

//   void _toggleMode() {
//     setState(() {
//       _isLogin = !_isLogin;
//     });
//     _modeTransitionController.forward(from: 0.0);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final responsive = Responsive(context);

//     return BlocListener<AuthCubit, AuthState>(
//       listener: (context, state) {
//         if (state is SignInSuccess) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => const RootPage()),
//           );
//         } else if (state is SignInError) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(state.error.tr())),
//           );
//         } else if (state is SignUpSuccess) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('auth_check_email_verify'.tr())),
//           );
//         } else if (state is SignUpError) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(state.error.tr())),
//           );
//         }
//       },
//       child: Scaffold(
//         body: Stack(
//           children: [
//             _buildCosmicBackground(isDark),
//             SafeArea(
//             child: Center(
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.symmetric(
//                   horizontal: responsive.sp(20),
//                   vertical: responsive.sp(40),
//                 ),
//                 child: ConstrainedBox(
//                   constraints: BoxConstraints(maxWidth: responsive.sp(440)),
//                   child: Column(
//                     children: [
//                       _buildHeader(isDark, responsive),
//                       Gap(responsive.sp(40)),
//                       _buildGlassCard(isDark, responsive),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//       ),
//     );
//   }

//   Widget _buildCosmicBackground(bool isDark) {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: isDark
//               ? [
//                   const Color(0xFF0F172A),
//                   const Color(0xFF1E293B),
//                   const Color(0xFF0F172A),
//                 ]
//               : [
//                   const Color(0xFFECFDF5),
//                   const Color(0xFFD1FAE5),
//                   const Color(0xFFA7F3D0),
//                 ],
//         ),
//       ),
//       child: Stack(
//         children: [..._buildFloatingOrbs(isDark), ..._buildSparkles()],
//       ),
//     );
//   }

//   List<Widget> _buildFloatingOrbs(bool isDark) {
//     return [
//       Positioned(
//         top: 100,
//         left: -50,
//         child: AnimatedBuilder(
//           animation: _floatController,
//           builder: (context, child) {
//             return Transform.translate(
//               offset: Offset(
//                 0,
//                 20 * math.sin(_floatController.value * 2 * math.pi),
//               ),
//               child: Container(
//                 width: 200,
//                 height: 200,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: RadialGradient(
//                     colors: [
//                       (isDark
//                               ? const Color(0xFF10B981)
//                               : const Color(0xFF10B981))
//                           .withValues(alpha: 0.2),
//                       Colors.transparent,
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//       Positioned(
//         bottom: 100,
//         right: -50,
//         child: AnimatedBuilder(
//           animation: _floatController,
//           builder: (context, child) {
//             return Transform.translate(
//               offset: Offset(
//                 0,
//                 -20 * math.sin(_floatController.value * 2 * math.pi + math.pi),
//               ),
//               child: Container(
//                 width: 250,
//                 height: 250,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: RadialGradient(
//                     colors: [
//                       (isDark
//                               ? const Color(0xFF0EA5E9)
//                               : const Color(0xFF0EA5E9))
//                           .withValues(alpha: 0.15),
//                       Colors.transparent,
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     ];
//   }

//   List<Widget> _buildSparkles() {
//     return List.generate(12, (index) {
//       return Positioned(
//         top: (index * 67.0) % 600 + 50,
//         left: (index * 111.0) % 350 + 20,
//         child: AnimatedBuilder(
//           animation: _sparkleController,
//           builder: (context, child) {
//             final offset = (index * 0.3) % 1.0;
//             final opacity =
//                 (0.3 +
//                         0.7 *
//                             math.sin(
//                               (_sparkleController.value + offset) * 2 * math.pi,
//                             ))
//                     .clamp(0.0, 1.0);
//             return Opacity(
//               opacity: opacity,
//               child: Container(
//                 width: 2 + (index % 3),
//                 height: 2 + (index % 3),
//                 decoration: const BoxDecoration(
//                   color: Color(0xFF10B981),
//                   shape: BoxShape.circle,
//                   boxShadow: [
//                     BoxShadow(color: Color(0xFF10B981), blurRadius: 4),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       );
//     });
//   }

//   Widget _buildHeader(bool isDark, Responsive responsive) {
//     return Column(
//       children: [
//         Container(
//           width: responsive.sp(80),
//           height: responsive.sp(80),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(responsive.radius(20)),
//             gradient: const LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [Color(0xFF10B981), Color(0xFF0EA5E9)],
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: const Color(0xFF10B981).withValues(alpha: 0.4),
//                 blurRadius: responsive.sp(20),
//                 offset: Offset(0, responsive.sp(8)),
//               ),
//             ],
//           ),
//           child: Center(
//             child: Text(
//               'ق',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: responsive.fontSize(36),
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         ),
//         Gap(responsive.sp(20)),
//         ShaderMask(
//           shaderCallback: (bounds) => const LinearGradient(
//             colors: [Color(0xFF10B981), Color(0xFF0EA5E9)],
//           ).createShader(bounds),
//           child: Text(
//             'FurQan',
//             style: TextStyle(
//               fontSize: responsive.fontSize(32),
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//               letterSpacing: 1.2,
//             ),
//           ),
//         ),
//         Gap(responsive.sp(8)),
//         Text(
//           'app_subtitle'.tr(),
//           style: TextStyle(
//             fontSize: responsive.fontSize(14),
//             color: isDark
//                 ? Colors.white.withValues(alpha: 0.6)
//                 : Colors.black.withValues(alpha: 0.5),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildGlassCard(bool isDark, Responsive responsive) {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(responsive.radius(28)),
//       child: BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
//         child: Container(
//           decoration: BoxDecoration(
//             color: isDark
//                 ? Colors.white.withValues(alpha: 0.05)
//                 : Colors.white.withValues(alpha: 0.7),
//             borderRadius: BorderRadius.circular(responsive.radius(28)),
//             border: Border.all(
//               color: isDark
//                   ? Colors.white.withValues(alpha: 0.1)
//                   : Colors.white.withValues(alpha: 0.3),
//               width: 1.5,
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
//                 blurRadius: responsive.sp(30),
//                 offset: Offset(0, responsive.sp(15)),
//               ),
//             ],
//           ),
//           child: Column(
//             children: [_buildModeTabs(isDark, responsive), _buildFormContent(isDark, responsive)],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildModeTabs(bool isDark, Responsive responsive) {
//     return Container(
//       margin: EdgeInsets.all(responsive.sp(8)),
//       padding: EdgeInsets.all(responsive.sp(4)),
//       decoration: BoxDecoration(
//         color: isDark
//             ? Colors.black.withValues(alpha: 0.2)
//             : Colors.black.withValues(alpha: 0.05),
//         borderRadius: BorderRadius.circular(responsive.radius(20)),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: _buildModeTab(
//               label: 'auth_sign_in'.tr(),
//               isActive: _isLogin,
//               onTap: () {
//                 if (!_isLogin) _toggleMode();
//               },
//               isDark: isDark,
//               responsive: responsive,
//             ),
//           ),
//           Expanded(
//             child: _buildModeTab(
//               label: 'auth_sign_up'.tr(),
//               isActive: !_isLogin,
//               onTap: () {
//                 if (_isLogin) _toggleMode();
//               },
//               isDark: isDark,
//               responsive: responsive,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildModeTab({
//     required String label,
//     required bool isActive,
//     required VoidCallback onTap,
//     required bool isDark,
//     required Responsive responsive,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 300),
//         curve: Curves.easeOutCubic,
//         padding: EdgeInsets.symmetric(vertical: responsive.sp(12)),
//         decoration: BoxDecoration(
//           gradient: isActive
//               ? const LinearGradient(
//                   colors: [Color(0xFF10B981), Color(0xFF0EA5E9)],
//                 )
//               : null,
//           borderRadius: BorderRadius.circular(responsive.radius(16)),
//           boxShadow: isActive
//               ? [
//                   BoxShadow(
//                     color: const Color(0xFF10B981).withValues(alpha: 0.3),
//                     blurRadius: responsive.sp(8),
//                     offset: Offset(0, responsive.sp(4)),
//                   ),
//                 ]
//               : null,
//         ),
//         child: Text(
//           label,
//           textAlign: TextAlign.center,
//           style: TextStyle(
//             fontSize: responsive.fontSize(15),
//             fontWeight: FontWeight.w600,
//             color: isActive
//                 ? Colors.white
//                 : (isDark
//                       ? Colors.white.withValues(alpha: 0.5)
//                       : Colors.black.withValues(alpha: 0.5)),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildFormContent(bool isDark, Responsive responsive) {
//     return Padding(
//       padding: EdgeInsets.all(responsive.sp(24)),
//       child: Form(
//         key: _formKey,
//         child: Column(
//           children: [
//             _buildSocialButtons(isDark, responsive),
//             Gap(responsive.sp(24)),
//             Row(
//               children: [
//                 Expanded(
//                   child: Container(
//                     height: 1,
//                     color: isDark
//                         ? Colors.white.withValues(alpha: 0.1)
//                         : Colors.black.withValues(alpha: 0.1),
//                   ),
//                 ),
//                 Padding(
//                   padding: EdgeInsets.symmetric(horizontal: responsive.sp(16)),
//                   child: Text(
//                     'auth_or'.tr(),
//                     style: TextStyle(
//                       fontSize: responsive.fontSize(13),
//                       color: isDark
//                           ? Colors.white.withValues(alpha: 0.4)
//                           : Colors.black.withValues(alpha: 0.4),
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   child: Container(
//                     height: 1,
//                     color: isDark
//                         ? Colors.white.withValues(alpha: 0.1)
//                         : Colors.black.withValues(alpha: 0.1),
//                   ),
//                 ),
//               ],
//             ),
//             Gap(responsive.sp(24)),
//             AnimatedSize(
//               duration: const Duration(milliseconds: 300),
//               child: Column(
//                 children: [
//                   if (!_isLogin) ...[
//                     _buildGlassInput(
//                       controller: _nameController,
//                       hint: 'auth_full_name'.tr(),
//                       icon: Iconsax.user,
//                       isDark: isDark,
//                       responsive: responsive,
//                       validator: (value) {
//                         if (!_isLogin && (value == null || value.isEmpty)) {
//                           return 'auth_enter_name'.tr();
//                         }
//                         return null;
//                       },
//                     ),
//                     Gap(responsive.sp(16)),
//                   ],
//                   _buildGlassInput(
//                     controller: _emailController,
//                     hint: 'auth_email'.tr(),
//                     icon: Iconsax.sms,
//                     isDark: isDark,
//                     responsive: responsive,
//                     keyboardType: TextInputType.emailAddress,
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'auth_enter_email'.tr();
//                       }
//                       if (!value.contains('@')) {
//                         return 'auth_valid_email'.tr();
//                       }
//                       return null;
//                     },
//                   ),
//                   Gap(responsive.sp(16)),
//                   _buildGlassInput(
//                     controller: _passwordController,
//                     hint: 'auth_password'.tr(),
//                     icon: Iconsax.lock,
//                     isDark: isDark,
//                     responsive: responsive,
//                     obscureText: !_showPassword,
//                     suffixIcon: IconButton(
//                       icon: Icon(
//                         _showPassword ? Iconsax.eye : Iconsax.eye_slash,
//                         color: isDark
//                             ? Colors.white.withValues(alpha: 0.5)
//                             : Colors.black.withValues(alpha: 0.5),
//                         size: responsive.iconSize(20),
//                       ),
//                       onPressed: () =>
//                           setState(() => _showPassword = !_showPassword),
//                     ),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'auth_enter_password'.tr();
//                       }
//                       if (value.length < 6) {
//                         return 'auth_password_length'.tr();
//                       }
//                       return null;
//                     },
//                   ),
//                   if (!_isLogin) ...[
//                     Gap(responsive.sp(16)),
//                     _buildGlassInput(
//                       controller: _confirmPasswordController,
//                       hint: 'auth_confirm_password'.tr(),
//                       icon: Iconsax.lock,
//                       isDark: isDark,
//                       responsive: responsive,
//                       obscureText: !_showPassword,
//                       validator: (value) {
//                         if (!_isLogin && value != _passwordController.text) {
//                           return 'auth_passwords_do_not_match'.tr();
//                         }
//                         return null;
//                       },
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//             if (_isLogin) ...[
//               Gap(responsive.sp(12)),
//               Align(
//                 alignment: Alignment.centerRight,
//                 child: GestureDetector(
//                   onTap: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => ResetPasswordScreen(
//                           onBackToLogin: () => Navigator.pop(context),
//                         ),
//                       ),
//                     );
//                   },
//                   child: Text(
//                     'auth_forgot_password'.tr(),
//                     style: TextStyle(
//                       fontSize: responsive.fontSize(13),
//                       color: const Color(0xFF10B981),
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//             Gap(responsive.sp(24)),
//             _buildSubmitButton(isDark, responsive),
//             Gap(responsive.sp(16)),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(
//                   Icons.auto_awesome,
//                   color: const Color(0xFF10B981),
//                   size: responsive.iconSize(14),
//                 ),
//                 Gap(responsive.sp(6)),
//                 Text(
//                   'auth_sync_progress'.tr(),
//                   style: TextStyle(
//                     fontSize: responsive.fontSize(12),
//                     color: isDark
//                         ? Colors.white.withValues(alpha: 0.4)
//                         : Colors.black.withValues(alpha: 0.4),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSocialButtons(bool isDark, Responsive responsive) {
//     return Column(
//       children: [
//         BlocConsumer<AuthCubit, AuthState>(
//           listener: (context, state) {
//             if (state is GoogleAuthSuccess) {
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const RootPage()),
//               );
//             } else if (state is GoogleAuthError) {
//               ScaffoldMessenger.of(
//                 context,
//               ).showSnackBar(SnackBar(content: Text(state.error)));
//             }
//           },
//           builder: (context, state) {
//             return _buildSocialButton(
//               label: 'Google',
//               icon: SvgPicture.asset(
//                 "assets/svgs/google-svgrepo-com.svg", // Fixed path potentially
//                 width: responsive.sp(20),
//                 height: responsive.sp(20),
//               ),
//               onTap: () => context.read<AuthCubit>().googleSignIn(),
//               isLoading: state is GoogleAuthLoading,
//               isDark: isDark,
//               responsive: responsive,
//             );
//           },
//         ),
//         Gap(responsive.sp(12)),
//         BlocConsumer<AuthCubit, AuthState>(
//           listener: (context, state) {
//             if (state is FacebookAuthSuccess) {
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const RootPage()),
//               );
//             } else if (state is FacebookAuthError) {
//               ScaffoldMessenger.of(
//                 context,
//               ).showSnackBar(SnackBar(content: Text(state.error)));
//             }
//           },
//           builder: (context, state) {
//             return _buildSocialButton(
//               label: 'Facebook',
//               icon: Icon(
//                 Icons.facebook,
//                 color: const Color(0xFF1877F2),
//                 size: responsive.iconSize(20),
//               ),
//               onTap: () => context.read<AuthCubit>().signInWithFacebook(),
//               isLoading: state is FacebookAuthLoading,
//               isDark: isDark,
//               responsive: responsive,
//             );
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildSocialButton({
//     required String label,
//     required Widget icon,
//     required VoidCallback onTap,
//     required bool isLoading,
//     required bool isDark,
//     required Responsive responsive,
//   }) {
//     return InkWell(
//       onTap: isLoading ? null : onTap,
//       borderRadius: BorderRadius.circular(responsive.radius(14)),
//       child: Container(
//         height: responsive.sp(52),
//         decoration: BoxDecoration(
//           color: isDark
//               ? Colors.white.withValues(alpha: 0.05)
//               : Colors.white.withValues(alpha: 0.5),
//           borderRadius: BorderRadius.circular(responsive.radius(14)),
//           border: Border.all(
//             color: isDark
//                 ? Colors.white.withValues(alpha: 0.1)
//                 : Colors.black.withValues(alpha: 0.1),
//           ),
//         ),
//         child: Center(
//           child: isLoading
//               ? SizedBox(
//                   width: responsive.sp(20),
//                   height: responsive.sp(20),
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     color: isDark ? Colors.white : Colors.black,
//                   ),
//                 )
//               : Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     icon,
//                     Gap(responsive.sp(12)),
//                     Text(
//                       'auth_continue_with'.tr(namedArgs: {'provider': label}),
//                       style: TextStyle(
//                         fontSize: responsive.fontSize(14),
//                         fontWeight: FontWeight.w600,
//                         color: isDark ? Colors.white : Colors.black87,
//                       ),
//                     ),
//                   ],
//                 ),
//         ),
//       ),
//     );
//   }

//   Widget _buildGlassInput({
//     required TextEditingController controller,
//     required String hint,
//     required IconData icon,
//     required bool isDark,
//     required Responsive responsive,
//     bool obscureText = false,
//     TextInputType? keyboardType,
//     Widget? suffixIcon,
//     String? Function(String?)? validator,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: isDark
//             ? Colors.white.withValues(alpha: 0.05)
//             : Colors.white.withValues(alpha: 0.5),
//         borderRadius: BorderRadius.circular(responsive.radius(14)),
//         border: Border.all(
//           color: isDark
//               ? Colors.white.withValues(alpha: 0.1)
//               : Colors.black.withValues(alpha: 0.08),
//         ),
//       ),
//       child: TextFormField(
//         controller: controller,
//         obscureText: obscureText,
//         keyboardType: keyboardType,
//         validator: validator,
//         style: TextStyle(
//           color: isDark ? Colors.white : Colors.black,
//           fontSize: responsive.fontSize(14),
//         ),
//         decoration: InputDecoration(
//           hintText: hint,
//           hintStyle: TextStyle(
//             color: isDark
//                 ? Colors.white.withValues(alpha: 0.4)
//                 : Colors.black.withValues(alpha: 0.4),
//             fontSize: responsive.fontSize(14),
//           ),
//           prefixIcon: Icon(
//             icon,
//             color: isDark
//                 ? Colors.white.withValues(alpha: 0.5)
//                 : Colors.black.withValues(alpha: 0.5),
//             size: responsive.iconSize(20),
//           ),
//           suffixIcon: suffixIcon,
//           border: InputBorder.none,
//           contentPadding: EdgeInsets.symmetric(
//             horizontal: responsive.sp(16),
//             vertical: responsive.sp(16),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSubmitButton(bool isDark, Responsive responsive) {
//     return BlocBuilder<AuthCubit, AuthState>(
//       builder: (context, state) {
//         final isLoading = state is SignInLoading || state is SignUpLoading;
//         return Container(
//           width: double.infinity,
//           height: responsive.sp(56),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(responsive.radius(16)),
//             gradient: const LinearGradient(
//               colors: [Color(0xFF10B981), Color(0xFF0EA5E9)],
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: const Color(0xFF10B981).withValues(alpha: 0.3),
//                 blurRadius: responsive.sp(12),
//                 offset: Offset(0, responsive.sp(6)),
//               ),
//             ],
//           ),
//           child: ElevatedButton(
//             onPressed: isLoading ? null : _handleSubmit,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.transparent,
//               shadowColor: Colors.transparent,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(responsive.radius(16)),
//               ),
//             ),
//             child: isLoading
//                 ? SizedBox(
//                     width: responsive.sp(24),
//                     height: responsive.sp(24),
//                     child: const CircularProgressIndicator(
//                       color: Colors.white,
//                       strokeWidth: 2,
//                     ),
//                   )
//                 : Text(
//                     _isLogin ? 'auth_sign_in'.tr() : 'auth_sign_up'.tr(),
//                     style: TextStyle(
//                       fontSize: responsive.fontSize(16),
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//           ),
//         );
//       },
//     );
//   }
// }
