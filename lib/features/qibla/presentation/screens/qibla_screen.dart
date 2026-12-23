import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/services/location_service.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/qibla/data/models/qibla_response.dart';
import 'package:furqan/features/qibla/data/qibla_compass_math.dart';
import 'package:furqan/features/qibla/data/qibla_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen>
    with TickerProviderStateMixin {
  double? _heading;
  QiblaData? _qiblaData;
  double? _distanceToKaaba;
  bool _isLoading = true;
  String? _error;
  bool _isFacingQibla = false;
  bool _hasVibrated = false;
  bool _needsCalibration = false;

  final CompassHeadingSmoother _headingSmoother = CompassHeadingSmoother();

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  StreamSubscription<CompassEvent>? _compassSubscription;

  @override
  void initState() {
    super.initState();
    // Lock to portrait mode
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _initQibla();
  }

  @override
  void dispose() {
    _compassSubscription?.cancel();
    _pulseController.dispose();
    // Restore all orientations when leaving
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  Future<void> _initQibla() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final locationService = LocationService(prefs);
      final qiblaService = QiblaService(prefs);

      // Get user position from cache/location service
      final position = await locationService.getCurrentLocation();

      if (position == null) {
        setState(() {
          _error = 'qibla_location_required'.tr();
          _isLoading = false;
        });
        return;
      }

      // Get Qibla direction
      final qiblaData = await qiblaService.getQiblaDirection(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      if (qiblaData == null) {
        setState(() {
          _error = 'qibla_fetch_error'.tr();
          _isLoading = false;
        });
        return;
      }

      // Calculate distance
      final distance = qiblaService.calculateDistanceToKaaba(
        position.latitude,
        position.longitude,
      );

      setState(() {
        _qiblaData = qiblaData;
        _distanceToKaaba = distance;
        _isLoading = false;
      });

      // Start listening to compass
      _startCompass();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _startCompass() {
    _compassSubscription?.cancel();
    _headingSmoother.reset();
    _compassSubscription = FlutterCompass.events?.listen((event) {
      if (!mounted) return;
      final rawHeading = event.heading;
      if (rawHeading == null || rawHeading.isNaN) return;

      final smoothed = _headingSmoother.update(rawHeading);
      final lowAccuracy = CompassHeadingSmoother.needsCalibration(
        event.accuracy,
      );

      setState(() {
        _heading = smoothed;
        _needsCalibration = lowAccuracy;
      });
      _checkQiblaAlignment();
    });
  }

  void _checkQiblaAlignment() {
    if (_heading == null || _qiblaData == null) return;

    final diff = QiblaCompassMath.shortestAngleDelta(
      _heading!,
      _qiblaData!.direction,
    ).abs();

    // Consider facing Qibla if within 5 degrees
    final isFacing = diff < 5;

    if (isFacing != _isFacingQibla) {
      setState(() {
        _isFacingQibla = isFacing;
      });

      // Vibrate when aligned with Qibla (only once per alignment)
      if (isFacing && !_hasVibrated) {
        _vibrateOnAlignment();
        _hasVibrated = true;
      } else if (!isFacing) {
        _hasVibrated = false;
      }
    }
  }

  Future<void> _vibrateOnAlignment() async {
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      HapticFeedback.heavyImpact();
      await Vibration.vibrate(duration: 200, amplitude: 128);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);
    final isArabic = context.locale.languageCode == 'ar';

    return Stack(
      children: [
        const AnimatedBackground(),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Column(
              children: [
                if (!responsive.isLandscape)
                  _buildHeader(isDark, responsive, isArabic),
                Expanded(
                  child: _isLoading
                      ? _buildLoadingState(isDark, responsive)
                      : _error != null
                      ? _buildErrorState(isDark, responsive, isArabic)
                      : _buildCompassContent(isDark, responsive, isArabic),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(bool isDark, Responsive responsive, bool isArabic) {
    return Padding(
      padding: EdgeInsets.all(responsive.sp(16)),
      child: Row(
        children: [
          const AppBackButton(),
          SizedBox(width: responsive.sp(16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'qibla_title'.tr(),
                  style: TextStyle(
                    fontSize: responsive.isLandscape
                        ? 18
                        : responsive.fontSize(24),
                    fontWeight: FontWeight.bold,
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  'qibla_subtitle'.tr(),
                  style: TextStyle(
                    fontSize: responsive.isLandscape
                        ? 11
                        : responsive.fontSize(13),
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(bool isDark, Responsive responsive) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: responsive.sp(60),
            height: responsive.sp(60),
            child: const CircularProgressIndicator(
              strokeWidth: 3,
              color: Color(0xFF10B981),
            ),
          ),
          VGap(responsive.sp(24)),
          Text(
            'qibla_loading'.tr(),
            style: TextStyle(
              fontSize: responsive.fontSize(16),
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(bool isDark, Responsive responsive, bool isArabic) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(responsive.sp(32)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(responsive.sp(24)),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.explore_off_rounded,
                size: responsive.iconSize(64),
                color: Colors.redAccent,
              ),
            ),
            VGap(responsive.sp(24)),
            Text(
              _error ?? 'qibla_error'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: responsive.fontSize(16),
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            VGap(responsive.sp(24)),
            ElevatedButton.icon(
              onPressed: _initQibla,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(
                'common_retry'.tr(),
                style: TextStyle(
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.sp(32),
                  vertical: responsive.sp(16),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(responsive.radius(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompassContent(
    bool isDark,
    Responsive responsive,
    bool isArabic,
  ) {
    if (responsive.isLandscape) {
      final compassSize = (responsive.safeHeight * 0.5).clamp(100.0, 160.0);

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Column: Compass (Main Visual) - MOVED HEADER TO BUILD
            // Wait, build() calls _buildHeader already.
            // In build():
            // _buildHeader(...)
            // Expanded(child: _buildCompassContent(...)
            // So _buildCompassContent should NOT contain _buildHeader if it's already in build.

            // In Landscape PrayerTimes, the Header IS inside the scroll view of the left column.
            // If I want "Exactly like PrayerTimes", I should probably put header inside.
            // But build() puts header OUTSIDE Expanded.

            // If I want to match PrayerTimes structure effectively,
            // I should ignore the outer header in landscape?
            // Or just put Compass here.

            // Let's look at build() again.
            // Column( children: [ _buildHeader, Expanded(...) ] )
            // This means Header is ALWAYS at the top.

            // In Portrait PrayerTimes: Header is at top.
            // In Landscape PrayerTimes: Header is inside the Left Column.

            // So if I want Landscape to have Header in Left Column, I need to conditionally hide the outer header in build().

            // For now, I'll keep the outer header.
            // So Landscape will differ slightly: Header is full width at top, then split columns below.
            // This is acceptable and often better for Qibla.
            Expanded(
              flex: 5,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(8.0),
                clipBehavior: Clip.none,
                child: Column(
                  children: [
                    _buildHeader(isDark, responsive, isArabic),
                    SizedBox(height: responsive.vsp(8)),
                    _buildCompass(isDark, responsive, compassSize),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 24),
            // Right Column: Details (Status, Cards)
            Expanded(
              flex: 6,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    SizedBox(height: responsive.vsp(8)),
                    _buildStatusIndicator(isDark, responsive, isArabic),
                    SizedBox(height: responsive.vsp(12)),
                    _buildDistanceCard(isDark, responsive, isArabic),
                    SizedBox(height: responsive.vsp(8)),
                    _buildDirectionCard(isDark, responsive, isArabic),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Portrait Layout
    final compassSize = responsive.sp(280).clamp(200.0, 350.0);
    return SingleChildScrollView(
      padding: EdgeInsets.all(responsive.sp(24)),
      child: Column(
        children: [
          _buildStatusIndicator(isDark, responsive, isArabic),
          if (_needsCalibration) ...[
            VGap(responsive.sp(12)),
            _buildCalibrationBanner(isDark, responsive, isArabic),
          ],
          VGap(responsive.sp(32)),
          _buildCompass(isDark, responsive, compassSize),
          VGap(responsive.sp(32)),
          _buildDistanceCard(isDark, responsive, isArabic),
          VGap(responsive.sp(16)),
          _buildDirectionCard(isDark, responsive, isArabic),
        ],
      ),
    );
  }

  Widget _buildCalibrationBanner(
    bool isDark,
    Responsive responsive,
    bool isArabic,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.sp(14),
        vertical: responsive.sp(10),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(responsive.radius(12)),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.screen_rotation_alt_rounded,
            color: Color(0xFFF59E0B),
            size: 20,
          ),
          SizedBox(width: responsive.sp(10)),
          Expanded(
            child: Text(
              isArabic
                  ? 'دقة البوصلة منخفضة: حرّك الهاتف على شكل الرقم 8 للمعايرة'
                  : 'Low compass accuracy: move your phone in a figure-8 motion to calibrate',
              style: TextStyle(
                fontSize: responsive.fontSize(12),
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: isDark ? Colors.amber.shade200 : Colors.amber.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(
    bool isDark,
    Responsive responsive,
    bool isArabic,
  ) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _isFacingQibla ? _pulseAnimation.value : 1.0,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: responsive.isLandscape ? 16 : responsive.sp(24),
              vertical: responsive.isLandscape ? 6 : responsive.sp(12),
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isFacingQibla
                    ? [const Color(0xFF059669), const Color(0xFF10B981)]
                    : [const Color(0xFFF59E0B), const Color(0xFFFBBF24)],
              ),
              borderRadius: BorderRadius.circular(
                responsive.radius(responsive.isLandscape ? 16 : 24),
              ),
              boxShadow: [
                BoxShadow(
                  color: _isFacingQibla
                      ? const Color(0xFF10B981).withValues(alpha: 0.4)
                      : const Color(0xFFF59E0B).withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isFacingQibla
                      ? Icons.check_circle_rounded
                      : Icons.explore_rounded,
                  color: Colors.white,
                  size: responsive.isLandscape ? 18 : responsive.iconSize(24),
                ),
                SizedBox(width: responsive.sp(8)),
                Text(
                  _isFacingQibla
                      ? 'qibla_aligned'.tr()
                      : 'qibla_not_aligned'.tr(),
                  style: TextStyle(
                    fontSize: responsive.isLandscape
                        ? 13
                        : responsive.fontSize(16),
                    fontWeight: FontWeight.bold,
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompass(bool isDark, Responsive responsive, double size) {
    final heading = _heading ?? 0;
    final qiblaDirection = _qiblaData?.direction ?? 0;

    // Calculate the rotation needed for the Qibla indicator
    // The compass needle should point to Qibla considering current heading
    final qiblaRotation = (qiblaDirection - heading) * (math.pi / 180);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: isDark
              ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
              : [Colors.white, Colors.grey.shade100],
        ),
        border: Border.all(
          color: _isFacingQibla
              ? const Color(0xFF10B981)
              : isDark
              ? Colors.white.withValues(alpha: 0.2)
              : Colors.grey.shade300,
          width: 4,
        ),
        boxShadow: [
          BoxShadow(
            color: _isFacingQibla
                ? const Color(0xFF10B981).withValues(alpha: 0.3)
                : Colors.black.withValues(alpha: 0.2),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Compass markings
          _buildCompassMarkings(isDark, responsive, size),

          // Compass rose (rotates with heading)
          Transform.rotate(
            angle: -heading * (math.pi / 180),
            child: _buildCompassRose(isDark, responsive, size),
          ),

          // Qibla direction indicator
          Transform.rotate(
            angle: qiblaRotation,
            child: _buildQiblaIndicator(responsive, size),
          ),

          // Center decoration
          _buildCenterDecoration(isDark, responsive),
        ],
      ),
    );
  }

  Widget _buildCompassMarkings(
    bool isDark,
    Responsive responsive,
    double size,
  ) {
    return CustomPaint(
      size: Size(size - 20, size - 20),
      painter: CompassMarkingsPainter(isDark: isDark),
    );
  }

  Widget _buildCompassRose(bool isDark, Responsive responsive, double size) {
    final directions = ['N', 'E', 'S', 'W'];
    final arabicDirections = ['ش', 'شر', 'ج', 'غ'];
    final isArabic = context.locale.languageCode == 'ar';

    return SizedBox(
      width: size - 40,
      height: size - 40,
      child: Stack(
        alignment: Alignment.center,
        children: List.generate(4, (index) {
          final angle = index * 90 * (math.pi / 180);
          final radius = (size - 80) / 2;
          final x = radius * math.sin(angle);
          final y = -radius * math.cos(angle);

          return Positioned(
            left: (size - 40) / 2 + x - 15,
            top: (size - 40) / 2 + y - 12,
            child: Text(
              isArabic ? arabicDirections[index] : directions[index],
              style: TextStyle(
                fontSize: responsive.isLandscape ? 12 : responsive.fontSize(16),
                fontWeight: FontWeight.bold,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: index == 0
                    ? Colors.red
                    : isDark
                    ? Colors.white70
                    : Colors.black54,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildQiblaIndicator(Responsive responsive, double size) {
    return Container(
      width: size - 60,
      height: size - 60,
      alignment: Alignment.topCenter,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(
              responsive.isLandscape ? 4 : responsive.sp(8),
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF10B981).withValues(alpha: 0.5),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(
              FlutterIslamicIcons.mosque,
              color: Colors.white,
              size: responsive.isLandscape ? 14 : responsive.iconSize(20),
            ),
          ),
          Container(
            width: 3,
            height: responsive.isLandscape ? 20 : responsive.sp(40),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF10B981),
                  const Color(0xFF10B981).withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterDecoration(bool isDark, Responsive responsive) {
    return Container(
      width: responsive.isLandscape ? 30 : responsive.sp(50),
      height: responsive.isLandscape ? 30 : responsive.sp(50),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF059669), Color(0xFF10B981)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.4),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Icon(
        Icons.navigation_rounded,
        color: Colors.white,
        size: responsive.isLandscape ? 16 : responsive.iconSize(24),
      ),
    );
  }

  Widget _buildDistanceCard(bool isDark, Responsive responsive, bool isArabic) {
    if (_distanceToKaaba == null) return const SizedBox.shrink();
    final isLandscape = responsive.isLandscape;

    // Use shorter distance string if it's too long
    String distanceStr = _distanceToKaaba!.toStringAsFixed(1);

    return Container(
      padding: EdgeInsets.all(isLandscape ? 12 : responsive.sp(16)),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E293B).withValues(alpha: 0.8)
            : Colors.white,
        borderRadius: BorderRadius.circular(
          responsive.radius(isLandscape ? 12 : 16),
        ),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: isLandscape ? 8 : 15,
            offset: Offset(0, isLandscape ? 3 : 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isLandscape ? 8 : responsive.sp(10)),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(
                responsive.radius(isLandscape ? 8 : 10),
              ),
            ),
            child: Icon(
              Icons.location_on_rounded,
              color: const Color(0xFF10B981),
              size: isLandscape ? 18 : responsive.iconSize(22),
            ),
          ),
          SizedBox(width: isLandscape ? 12 : responsive.sp(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'qibla_distance_to_kaaba'.tr(),
                  style: TextStyle(
                    fontSize: isLandscape ? 10 : responsive.fontSize(12),
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                Text(
                  'qibla_distance_km'.tr(
                    namedArgs: {
                      'distance': localizeNumber(
                        double.parse(distanceStr),
                        context,
                        decimalPlaces: 1,
                      ),
                    },
                  ),
                  style: TextStyle(
                    fontSize: isLandscape ? 14 : responsive.fontSize(16),
                    fontWeight: FontWeight.bold,
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDirectionCard(
    bool isDark,
    Responsive responsive,
    bool isArabic,
  ) {
    if (_qiblaData == null) return const SizedBox.shrink();
    final isLandscape = responsive.isLandscape;
    final heading = _heading ?? 0;
    final qiblaDirection = _qiblaData?.direction ?? 0;

    // Calculate smallest signed difference in [-180, 180)
    final diff = QiblaCompassMath.shortestAngleDelta(heading, qiblaDirection);

    String message;
    IconData icon;
    Color color;
    Color bgColor;

    if (diff.abs() < 5) {
      message = 'qibla_perfect_direction'.tr();
      icon = Icons.check_circle_rounded;
      color = const Color(0xFF10B981);
      bgColor = const Color(0xFF10B981).withValues(alpha: 0.1);
    } else if (diff > 0) {
      message = 'qibla_turn_right'.tr();
      icon = Icons.turn_right_rounded;
      color = const Color(0xFFF59E0B);
      bgColor = const Color(0xFFF59E0B).withValues(alpha: 0.1);
    } else {
      message = 'qibla_turn_left'.tr();
      icon = Icons.turn_left_rounded;
      color = const Color(0xFFF59E0B);
      bgColor = const Color(0xFFF59E0B).withValues(alpha: 0.1);
    }

    return Container(
      padding: EdgeInsets.all(isLandscape ? 12 : responsive.sp(16)),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E293B).withValues(alpha: 0.8)
            : Colors.white,
        borderRadius: BorderRadius.circular(
          responsive.radius(isLandscape ? 12 : 16),
        ),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: isLandscape ? 8 : 15,
            offset: Offset(0, isLandscape ? 3 : 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isLandscape ? 8 : responsive.sp(10)),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(
                responsive.radius(isLandscape ? 8 : 10),
              ),
            ),
            child: Icon(
              icon,
              color: color,
              size: isLandscape ? 18 : responsive.iconSize(22),
            ),
          ),
          SizedBox(width: isLandscape ? 12 : responsive.sp(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'qibla_direction_from_north'.tr(),
                  style: TextStyle(
                    fontSize: isLandscape ? 10 : responsive.fontSize(12),
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: isLandscape ? 14 : responsive.fontSize(16),
                    fontWeight: FontWeight.bold,
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for compass markings
class CompassMarkingsPainter extends CustomPainter {
  final bool isDark;

  CompassMarkingsPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final majorPaint = Paint()
      ..color = isDark ? Colors.white70 : Colors.black54
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final minorPaint = Paint()
      ..color = isDark ? Colors.white30 : Colors.black26
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 360; i += 10) {
      final isMajor = i % 30 == 0;
      final paint = isMajor ? majorPaint : minorPaint;
      final length = isMajor ? 15.0 : 8.0;

      final angle = i * (math.pi / 180);
      final outerPoint = Offset(
        center.dx + radius * math.sin(angle),
        center.dy - radius * math.cos(angle),
      );
      final innerPoint = Offset(
        center.dx + (radius - length) * math.sin(angle),
        center.dy - (radius - length) * math.cos(angle),
      );

      canvas.drawLine(outerPoint, innerPoint, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
