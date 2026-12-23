part of 'qibla_screen.dart';

extension _CompassFace on _QiblaScreenState {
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
              ? [FurqanColors.nightRaised, FurqanColors.night]
              : [Colors.white, Colors.grey.shade100],
        ),
        border: Border.all(
          color: _isFacingQibla
              ? FurqanColors.emeraldBright
              : isDark
              ? Colors.white.withValues(alpha: 0.2)
              : Colors.grey.shade300,
          width: 4,
        ),
        boxShadow: [
          BoxShadow(
            color: _isFacingQibla
                ? FurqanColors.emeraldBright.withValues(alpha: 0.3)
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
                fontFamily: isArabic ? FurqanType.arabicFamily : null,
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
              color: FurqanColors.emeraldBright,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: FurqanColors.emeraldBright.withValues(alpha: 0.5),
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
                  FurqanColors.emeraldBright,
                  FurqanColors.emeraldBright.withValues(alpha: 0),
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
          colors: [FurqanColors.emerald, FurqanColors.emeraldBright],
        ),
        boxShadow: [
          BoxShadow(
            color: FurqanColors.emeraldBright.withValues(alpha: 0.4),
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
}
