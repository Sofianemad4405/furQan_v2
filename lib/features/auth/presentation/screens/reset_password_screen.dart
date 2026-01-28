// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:furqan/core/utils/responsive_ui.dart' hide Gap;
// import 'package:furqan/features/auth/presentation/cubit/auth_cubit.dart';
// import 'dart:ui';
// import 'dart:math' as math;

// import 'package:iconsax/iconsax.dart';

// /// Complete Reset Password Screen for Quran App
// /// Matches the exact design from React/Tailwind with glassmorphism and animations
// class ResetPasswordScreen extends StatefulWidget {
//   final VoidCallback onBackToLogin;

//   const ResetPasswordScreen({super.key, required this.onBackToLogin});

//   @override
//   State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
// }

// class _ResetPasswordScreenState extends State<ResetPasswordScreen>
//     with TickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   bool _isLoading = false;
//   bool _isSuccess = false;
//   bool _isDarkMode = false;

//   late AnimationController _circle1Controller;
//   late AnimationController _circle2Controller;
//   late AnimationController _circle3Controller;
//   late AnimationController _fadeController;
//   late AnimationController _successController;

//   @override
//   void initState() {
//     super.initState();
//     _initAnimations();
//   }

//   void _initAnimations() {
//     _circle1Controller = AnimationController(
//       duration: const Duration(seconds: 8),
//       vsync: this,
//     )..repeat();

//     _circle2Controller = AnimationController(
//       duration: const Duration(seconds: 6),
//       vsync: this,
//     )..repeat();

//     _circle3Controller = AnimationController(
//       duration: const Duration(seconds: 4),
//       vsync: this,
//     )..repeat();

//     _fadeController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     )..forward();

//     _successController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );
//   }

//   @override
//   void dispose() {
//     _circle1Controller.dispose();
//     _circle2Controller.dispose();
//     _circle3Controller.dispose();
//     _fadeController.dispose();
//     _successController.dispose();
//     _emailController.dispose();
//     super.dispose();
//   }

//   void _toggleTheme() {
//     setState(() {
//       _isDarkMode = !_isDarkMode;
//     });
//   }

//   Future<void> _handleSubmit() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() {
//       _isLoading = true;
//     });

//     await context.read<AuthCubit>().resetPassword(
//       email: _emailController.text,
//       context: context,
//     );
//     // Simulate API call
//     await Future.delayed(const Duration(milliseconds: 1500));

//     setState(() {
//       _isLoading = false;
//       _isSuccess = true;
//     });

//     _successController.forward();
//   }

//   Future<void> _handleResend() async {
//     setState(() {
//       _isSuccess = false;
//     });
//     _successController.reset();
//     await _handleSubmit();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final colors = _isDarkMode ? _DarkColors() : _LightColors();
//     final responsive = Responsive(context);

//     return Scaffold(
//       body: Stack(
//         children: [
//           // Animated Background
//           _buildAnimatedBackground(colors, responsive),

//           // Main Content
//           SafeArea(
//             child: Center(
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.all(responsive.sp(16)),
//                 child: FadeTransition(
//                   opacity: _fadeController,
//                   child: SlideTransition(
//                     position:
//                         Tween<Offset>(
//                           begin: const Offset(0, 0.1),
//                           end: Offset.zero,
//                         ).animate(
//                           CurvedAnimation(
//                             parent: _fadeController,
//                             curve: Curves.easeOut,
//                           ),
//                         ),
//                     child: ConstrainedBox(
//                       constraints: BoxConstraints(maxWidth: responsive.sp(448)),
//                       child: _buildGlassContainer(colors, responsive),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),

//           // Theme Toggle Button
//           Positioned(top: responsive.sp(48), right: responsive.sp(16), child: _buildThemeToggle(colors, responsive)),
//         ],
//       ),
//     );
//   }

//   Widget _buildAnimatedBackground(ColorScheme colors, Responsive responsive) {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: colors.backgroundGradient,
//         ),
//       ),
//       child: Stack(
//         children: [
//           // Circle 1
//           AnimatedBuilder(
//             animation: _circle1Controller,
//             builder: (context, child) {
//               return Positioned(
//                 top: responsive.sp(40),
//                 left: responsive.sp(40),
//                 child: Transform.rotate(
//                   angle: _circle1Controller.value * 2 * math.pi,
//                   child: Transform.scale(
//                     scale:
//                         1.0 +
//                         0.2 * math.sin(_circle1Controller.value * 2 * math.pi),
//                     child: Container(
//                       width: responsive.sp(128),
//                       height: responsive.sp(128),
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         gradient: LinearGradient(
//                           colors: [
//                             colors.circleGradient1Start,
//                             colors.circleGradient1End,
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),

//           // Circle 2
//           AnimatedBuilder(
//             animation: _circle2Controller,
//             builder: (context, child) {
//               return Positioned(
//                 top: responsive.sp(160),
//                 right: responsive.sp(64),
//                 child: Transform.rotate(
//                   angle: -_circle2Controller.value * 2 * math.pi,
//                   child: Transform.scale(
//                     scale:
//                         1.2 -
//                         0.2 * math.sin(_circle2Controller.value * 2 * math.pi),
//                     child: Container(
//                       width: responsive.sp(96),
//                       height: responsive.sp(96),
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         gradient: LinearGradient(
//                           colors: [
//                             colors.circleGradient2Start,
//                             colors.circleGradient2End,
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),

//           // Circle 3
//           AnimatedBuilder(
//             animation: _circle3Controller,
//             builder: (context, child) {
//               return Positioned(
//                 bottom: responsive.sp(128),
//                 left: MediaQuery.of(context).size.width * 0.25,
//                 child: Transform.translate(
//                   offset: Offset(
//                     0,
//                     -responsive.sp(20) * math.sin(_circle3Controller.value * 2 * math.pi),
//                   ),
//                   child: Transform.scale(
//                     scale:
//                         1.0 +
//                         0.3 * math.sin(_circle3Controller.value * 2 * math.pi),
//                     child: Container(
//                       width: responsive.sp(80),
//                       height: responsive.sp(80),
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         gradient: LinearGradient(
//                           colors: [
//                             colors.circleGradient3Start,
//                             colors.circleGradient3End,
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildThemeToggle(ColorScheme colors, Responsive responsive) {
//     return GestureDetector(
//       onTap: _toggleTheme,
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(responsive.radius(16)),
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
//           child: Container(
//             width: responsive.sp(56),
//             height: responsive.sp(56),
//             decoration: BoxDecoration(
//               color: colors.glassBackground,
//               borderRadius: BorderRadius.circular(responsive.radius(16)),
//               border: Border.all(color: colors.glassBorder, width: 1),
//               boxShadow: [
//                 BoxShadow(
//                   color: colors.buttonShadow,
//                   blurRadius: responsive.sp(8),
//                   offset: Offset(0, responsive.sp(2)),
//                 ),
//               ],
//             ),
//             child: AnimatedSwitcher(
//               duration: const Duration(milliseconds: 300),
//               transitionBuilder: (child, animation) {
//                 return RotationTransition(
//                   turns: animation,
//                   child: FadeTransition(opacity: animation, child: child),
//                 );
//               },
//               child: Icon(
//                 _isDarkMode ? Icons.nightlight_round : Icons.wb_sunny_rounded,
//                 key: ValueKey(_isDarkMode),
//                 color: _isDarkMode
//                     ? const Color(0xFF60A5FA)
//                     : const Color(0xFFF59E0B),
//                 size: responsive.iconSize(24),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildGlassContainer(ColorScheme colors, Responsive responsive) {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(responsive.radius(24)),
//       child: BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
//         child: Container(
//           decoration: BoxDecoration(
//             color: colors.glassBackground,
//             borderRadius: BorderRadius.circular(responsive.radius(24)),
//             border: Border.all(color: colors.glassBorder, width: 1),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withValues(alpha: 0.1),
//                 blurRadius: responsive.sp(40),
//                 offset: Offset(0, responsive.sp(20)),
//               ),
//             ],
//           ),
//           child: Column(
//             children: [_buildHeader(colors, responsive), _buildContent(colors, responsive)],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader(ColorScheme colors, Responsive responsive) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.all(responsive.sp(32)),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: colors.headerGradient,
//         ),
//       ),
//       child: AnimatedSwitcher(
//         duration: const Duration(milliseconds: 300),
//         child: _isSuccess ? _buildSuccessHeader(colors, responsive) : _buildFormHeader(responsive),
//       ),
//     );
//   }

//   Widget _buildFormHeader(Responsive responsive) {
//     return Column(
//       key: const ValueKey('form'),
//       children: [
//         // Icon
//         TweenAnimationBuilder<double>(
//           duration: const Duration(milliseconds: 600),
//           tween: Tween(begin: 0.0, end: 1.0),
//           curve: Curves.elasticOut,
//           builder: (context, value, child) {
//             return Transform.scale(
//               scale: value,
//               child: Container(
//                 width: responsive.sp(64),
//                 height: responsive.sp(64),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(responsive.radius(16)),
//                   gradient: const LinearGradient(
//                     colors: [
//                       Color(0xFF10B981), // emerald-500
//                       Color(0xFF0D9488), // teal-600
//                     ],
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: const Color(0xFF10B981).withValues(alpha: 0.3),
//                       blurRadius: responsive.sp(16),
//                       offset: Offset(0, responsive.sp(4)),
//                     ),
//                   ],
//                 ),
//                 child: Icon(Iconsax.sms, color: Colors.white, size: responsive.iconSize(32)),
//               ),
//             );
//           },
//         ),
//         SizedBox(height: responsive.sp(16)),

//         // Title
//         ShaderMask(
//           shaderCallback: (bounds) => const LinearGradient(
//             colors: [
//               Color(0xFF059669), // emerald-600
//               Color(0xFF0D9488), // teal-600
//             ],
//           ).createShader(bounds),
//           child: Text(
//             'auth.resetPassword.title'.tr(),
//             style: TextStyle(
//               fontSize: responsive.fontSize(24),
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//           ),
//         ),
//         SizedBox(height: responsive.sp(8)),

//         // Subtitle
//         Text(
//           'auth.resetPassword.subtitle'.tr(),
//           textAlign: TextAlign.center,
//           style: TextStyle(
//             fontSize: responsive.fontSize(14),
//             color: _isDarkMode
//                 ? const Color(0xFFD1D5DB)
//                 : const Color(0xFF4B5563),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildSuccessHeader(ColorScheme colors, Responsive responsive) {
//     return ScaleTransition(
//       scale: _successController,
//       child: Column(
//         key: const ValueKey('success'),
//         children: [
//           // Success Icon
//           Container(
//             width: responsive.sp(64),
//             height: responsive.sp(64),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(responsive.radius(16)),
//               gradient: const LinearGradient(
//                 colors: [
//                   Color(0xFF10B981), // emerald-500
//                   Color(0xFF0D9488), // teal-600
//                 ],
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: const Color(0xFF10B981).withValues(alpha: 0.3),
//                   blurRadius: responsive.sp(16),
//                   offset: Offset(0, responsive.sp(4)),
//                 ),
//               ],
//             ),
//             child: Icon(
//               Icons.check_circle_outline,
//               color: Colors.white,
//               size: responsive.iconSize(32),
//             ),
//           ),
//           SizedBox(height: responsive.sp(16)),

//           // Title
//           ShaderMask(
//             shaderCallback: (bounds) => const LinearGradient(
//               colors: [
//                 Color(0xFF059669), // emerald-600
//                 Color(0xFF0D9488), // teal-600
//               ],
//             ).createShader(bounds),
//             child: Text(
//               'auth.resetPassword.checkEmail'.tr(),
//               style: TextStyle(
//                 fontSize: responsive.fontSize(24),
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//           SizedBox(height: responsive.sp(8)),

//           // Subtitle
//           Text(
//             'auth.resetPassword.sentLinkTo'.tr(),
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontSize: responsive.fontSize(14),
//               color: _isDarkMode
//                   ? const Color(0xFFD1D5DB)
//                   : const Color(0xFF4B5563),
//             ),
//           ),
//           SizedBox(height: responsive.sp(8)),

//           // Email
//           Text(
//             _emailController.text,
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontSize: responsive.fontSize(14),
//               fontWeight: FontWeight.w500,
//               color: const Color(0xFF059669),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildContent(ColorScheme colors, Responsive responsive) {
//     return Padding(
//       padding: EdgeInsets.all(responsive.sp(32)),
//       child: AnimatedSwitcher(
//         duration: const Duration(milliseconds: 300),
//         child: _isSuccess
//             ? _buildSuccessContent(colors, responsive)
//             : _buildFormContent(colors, responsive),
//       ),
//     );
//   }

//   Widget _buildFormContent(ColorScheme colors, Responsive responsive) {
//     return Form(
//       key: _formKey,
//       child: Column(
//         key: const ValueKey('form'),
//         children: [
//           // Email Field
//           ClipRRect(
//             borderRadius: BorderRadius.circular(responsive.radius(12)),
//             child: BackdropFilter(
//               filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: colors.inputBackground,
//                   borderRadius: BorderRadius.circular(responsive.radius(12)),
//                   border: Border.all(color: colors.glassBorder, width: 1),
//                 ),
//                 child: TextFormField(
//                   controller: _emailController,
//                   keyboardType: TextInputType.emailAddress,
//                   style: TextStyle(color: colors.textColor, fontSize: responsive.fontSize(14)),
//                   decoration: InputDecoration(
//                     fillColor: colors.inputBackground,
//                     hintText: 'auth.email'.tr(),
//                     hintStyle: TextStyle(color: colors.hintColor, fontSize: responsive.fontSize(14)),
//                     prefixIcon: Icon(
//                       Iconsax.sms,
//                       color: colors.iconColor,
//                       size: responsive.iconSize(20),
//                     ),
//                     border: InputBorder.none,
//                     contentPadding: EdgeInsets.symmetric(
//                       horizontal: responsive.sp(16),
//                       vertical: responsive.sp(14),
//                     ),
//                   ),
//                   validator: (value) {
//                     if (value == null || value.isEmpty) {
//                       return 'auth.enterEmail'.tr();
//                     }
//                     if (!value.contains('@')) {
//                       return 'auth.validEmail'.tr();
//                     }
//                     return null;
//                   },
//                 ),
//               ),
//             ),
//           ),
//           SizedBox(height: responsive.sp(24)),

//           // Info Box
//           Container(
//             padding: EdgeInsets.all(responsive.sp(16)),
//             decoration: BoxDecoration(
//               color: const Color(0xFF06B6D4).withValues(alpha: 0.1),
//               borderRadius: BorderRadius.circular(responsive.radius(12)),
//               border: Border.all(
//                 color: const Color(0xFF06B6D4).withValues(alpha: 0.2),
//                 width: 1,
//               ),
//             ),
//             child: Text(
//               'auth.resetPassword.instructions'.tr(),
//               style: TextStyle(fontSize: responsive.fontSize(14), color: colors.subtitleColor),
//             ),
//           ),
//           SizedBox(height: responsive.sp(24)),

//           // Submit Button
//           _buildGradientButton(
//             onPressed: _isLoading ? null : _handleSubmit,
//             responsive: responsive,
//             child: _isLoading
//                 ? SizedBox(
//                     width: responsive.sp(20),
//                     height: responsive.sp(20),
//                     child: const CircularProgressIndicator(
//                       strokeWidth: 2,
//                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                     ),
//                   )
//                 : Text(
//                     'auth.resetPassword.sendLink'.tr(),
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: responsive.fontSize(14),
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//           ),
//           SizedBox(height: responsive.sp(12)),

//           // Back to Login
//           _buildOutlineButton(
//             colors: colors,
//             onPressed: widget.onBackToLogin,
//             responsive: responsive,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(
//                   Icons.arrow_back,
//                   size: responsive.iconSize(20),
//                   color: Theme.of(context).colorScheme.onSurface,
//                 ),
//                 SizedBox(width: responsive.sp(8)),
//                 Text('auth.resetPassword.backToLogin'.tr()),
//               ],
//             ),
//           ),
//           SizedBox(height: responsive.sp(32)),

//           // Security Note
//           _buildSecurityNote(responsive),
//         ],
//       ),
//     );
//   }

//   Widget _buildSuccessContent(ColorScheme colors, Responsive responsive) {
//     return Column(
//       key: const ValueKey('success'),
//       children: [
//         // Instructions
//         Container(
//           padding: EdgeInsets.all(responsive.sp(16)),
//           decoration: BoxDecoration(
//             color: const Color(0xFF10B981).withValues(alpha: 0.1),
//             borderRadius: BorderRadius.circular(responsive.radius(12)),
//             border: Border.all(
//               color: const Color(0xFF10B981).withValues(alpha: 0.2),
//               width: 1,
//             ),
//           ),
//           child: Text(
//             'auth.resetPassword.successMessage'.tr(),
//             textAlign: TextAlign.center,
//             style: TextStyle(fontSize: responsive.fontSize(14), color: colors.subtitleColor),
//           ),
//         ),
//         SizedBox(height: responsive.sp(24)),

//         // Didn't receive email
//         Column(
//           children: [
//             Text(
//               'auth.resetPassword.noEmail'.tr(),
//               style: TextStyle(fontSize: responsive.fontSize(14), color: colors.dividerTextColor),
//             ),
//             SizedBox(height: responsive.sp(12)),
//             _buildOutlineButton(
//               colors: colors,
//               onPressed: _handleResend,
//               responsive: responsive,
//               child: Text('auth.resetPassword.resend'.tr()),
//             ),
//           ],
//         ),
//         SizedBox(height: responsive.sp(24)),

//         // Back to Login
//         _buildGradientButton(
//           onPressed: widget.onBackToLogin,
//           responsive: responsive,
//           child: Text(
//             'auth.resetPassword.backToLogin'.tr(),
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: responsive.fontSize(14),
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//         SizedBox(height: responsive.sp(32)),

//         // Security Note
//         _buildSecurityNote(responsive),
//       ],
//     );
//   }

//   Widget _buildGradientButton({
//     required VoidCallback? onPressed,
//     required Widget child,
//     required Responsive responsive,
//   }) {
//     return SizedBox(
//       width: double.infinity,
//       height: responsive.sp(48),
//       child: ElevatedButton(
//         onPressed: onPressed,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Colors.transparent,
//           shadowColor: Colors.transparent,
//           padding: EdgeInsets.zero,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(responsive.radius(12)),
//           ),
//         ),
//         child: Ink(
//           decoration: BoxDecoration(
//             gradient: const LinearGradient(
//               colors: [
//                 Color(0xFF10B981), // emerald-500
//                 Color(0xFF0D9488), // teal-600
//               ],
//             ),
//             borderRadius: BorderRadius.circular(responsive.radius(12)),
//             boxShadow: [
//               BoxShadow(
//                 color: const Color(0xFF10B981).withValues(alpha: 0.3),
//                 blurRadius: responsive.sp(8),
//                 offset: Offset(0, responsive.sp(4)),
//               ),
//             ],
//           ),
//           child: Container(alignment: Alignment.center, child: child),
//         ),
//       ),
//     );
//   }

//   Widget _buildOutlineButton({
//     required ColorScheme colors,
//     required VoidCallback onPressed,
//     required Widget child,
//     required Responsive responsive,
//   }) {
//     return SizedBox(
//       width: double.infinity,
//       height: responsive.sp(48),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: onPressed,
//           borderRadius: BorderRadius.circular(responsive.radius(12)),
//           child: Container(
//             decoration: BoxDecoration(
//               color: colors.inputBackground,
//               borderRadius: BorderRadius.circular(responsive.radius(12)),
//               border: Border.all(color: colors.glassBorder, width: 1),
//             ),
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(responsive.radius(12)),
//               child: BackdropFilter(
//                 filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
//                 child: Center(
//                   child: DefaultTextStyle(
//                     style: TextStyle(
//                       color: colors.textColor,
//                       fontSize: responsive.fontSize(14),
//                       fontWeight: FontWeight.w500,
//                     ),
//                     child: child,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSecurityNote(Responsive responsive) {
//     return Container(
//       padding: EdgeInsets.only(top: responsive.sp(24)),
//       decoration: BoxDecoration(
//         border: Border(
//           top: BorderSide(
//             color: _isDarkMode
//                 ? const Color(0x1AFFFFFF)
//                 : const Color(0x33FFFFFF),
//             width: 1,
//           ),
//         ),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.auto_awesome, color: const Color(0xFF10B981), size: responsive.iconSize(16)),
//           SizedBox(width: responsive.sp(8)),
//           Text(
//             'Your data is secure and encrypted',
//             style: TextStyle(
//               fontSize: responsive.fontSize(12),
//               color: _isDarkMode
//                   ? const Color(0xFF9CA3AF)
//                   : const Color(0xFF6B7280),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // Color Schemes (same as auth screen)
// abstract class ColorScheme {
//   List<Color> get backgroundGradient;
//   List<Color> get headerGradient;
//   Color get glassBackground;
//   Color get glassBorder;
//   Color get buttonShadow;
//   Color get textColor;
//   Color get subtitleColor;
//   Color get hintColor;
//   Color get iconColor;
//   Color get inputBackground;
//   Color get dividerColor;
//   Color get dividerTextColor;
//   Color get circleGradient1Start;
//   Color get circleGradient1End;
//   Color get circleGradient2Start;
//   Color get circleGradient2End;
//   Color get circleGradient3Start;
//   Color get circleGradient3End;
// }

// class _LightColors implements ColorScheme {
//   @override
//   List<Color> get backgroundGradient => [
//     const Color(0xFFECFDF5), // emerald-50
//     const Color(0xFFCCFBF1), // teal-50
//     const Color(0xFFECFEFF), // cyan-50
//   ];

//   @override
//   List<Color> get headerGradient => [
//     const Color(0x1A10B981), // emerald-500/10
//     const Color(0x1A14B8A6), // teal-500/10
//     const Color(0x1A06B6D4), // cyan-500/10
//   ];

//   @override
//   Color get glassBackground => const Color(0x1AFFFFFF); // white/10

//   @override
//   Color get glassBorder => const Color(0x33FFFFFF); // white/20

//   @override
//   Color get buttonShadow => const Color(0x14000000);

//   @override
//   Color get textColor => const Color(0xFF111827); // gray-900

//   @override
//   Color get subtitleColor => const Color(0xFF4B5563); // gray-600

//   @override
//   Color get hintColor => const Color(0xFF9CA3AF); // gray-400

//   @override
//   Color get iconColor => const Color(0xFF9CA3AF); // gray-400

//   @override
//   Color get inputBackground => const Color(0x0DFFFFFF); // white/5

//   @override
//   Color get dividerColor => const Color(0x33FFFFFF); // white/20

//   @override
//   Color get dividerTextColor => const Color(0xFF6B7280); // gray-500

//   @override
//   Color get circleGradient1Start => const Color(0x3310B981); // emerald-400/20

//   @override
//   Color get circleGradient1End => const Color(0x3314B8A6); // teal-400/20

//   @override
//   Color get circleGradient2Start => const Color(0x3306B6D4); // cyan-400/20

//   @override
//   Color get circleGradient2End => const Color(0x333B82F6); // blue-400/20

//   @override
//   Color get circleGradient3Start => const Color(0x3314B8A6); // teal-400/20

//   @override
//   Color get circleGradient3End => const Color(0x3310B981); // emerald-400/20
// }

// class _DarkColors implements ColorScheme {
//   @override
//   List<Color> get backgroundGradient => [
//     const Color(0xFF022C22), // emerald-950
//     const Color(0xFF042F2E), // teal-950
//     const Color(0xFF083344), // cyan-950
//   ];

//   @override
//   List<Color> get headerGradient => [
//     const Color(0x0D10B981), // emerald-400/5
//     const Color(0x0D14B8A6), // teal-400/5
//     const Color(0x0D06B6D4), // cyan-400/5
//   ];

//   @override
//   Color get glassBackground => const Color(0x33000000); // black/20

//   @override
//   Color get glassBorder => const Color(0x1AFFFFFF); // white/10

//   @override
//   Color get buttonShadow => const Color(0x33000000);

//   @override
//   Color get textColor => const Color(0xFFF9FAFB); // gray-50

//   @override
//   Color get subtitleColor => const Color(0xFFD1D5DB); // gray-300

//   @override
//   Color get hintColor => const Color(0xFF9CA3AF); // gray-400

//   @override
//   Color get iconColor => const Color(0xFF9CA3AF); // gray-400

//   @override
//   Color get inputBackground => const Color(0x1A000000); // black/10

//   @override
//   Color get dividerColor => const Color(0x1AFFFFFF); // white/10

//   @override
//   Color get dividerTextColor => const Color(0xFF9CA3AF); // gray-400

//   @override
//   Color get circleGradient1Start => const Color(0x3310B981); // emerald-400/20

//   @override
//   Color get circleGradient1End => const Color(0x3314B8A6); // teal-400/20

//   @override
//   Color get circleGradient2Start => const Color(0x3306B6D4); // cyan-400/20

//   @override
//   Color get circleGradient2End => const Color(0x333B82F6); // blue-400/20

//   @override
//   Color get circleGradient3Start => const Color(0x3314B8A6); // teal-400/20

//   @override
//   Color get circleGradient3End => const Color(0x3310B981); // emerald-400/20
// }
