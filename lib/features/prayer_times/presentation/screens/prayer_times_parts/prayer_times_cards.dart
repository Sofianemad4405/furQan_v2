part of '../prayer_times_screen.dart';

extension _PrayerTimesCards on _PrayerTimesScreenState {
  Widget _buildNextPrayerCard(bool isDark, Responsive responsive) {
    // Add null check to prevent platform exception
    if (_nextPrayer == null) {
      return const SizedBox.shrink();
    }

    final isLandscape = responsive.isLandscape;
    final nextPrayer = _nextPrayer!; // Safe to use after null check

    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _animationController,
              curve: const Interval(0, 1.0, curve: Curves.easeOut),
            ),
          ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    const Color(0xFF064E3B),
                    const Color(0xFF065F46),
                    const Color(0xFF047857),
                  ]
                : [
                    const Color(0xFF059669),
                    const Color(0xFF10B981),
                    const Color(0xFF34D399),
                  ],
          ),
          borderRadius: BorderRadius.circular(responsive.radius(24)),
          border: Border.all(
            color: isDark
                ? const Color(0xFFD4AF37).withValues(alpha: 0.3)
                : const Color(0xFFD4AF37).withValues(alpha: 0.5),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF10B981).withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(responsive.radius(24)),
          child: Stack(
            children: [
              // Decorative backgrounds - Scaled down for landscape
              Positioned(
                top: -30,
                right: -30,
                child: Opacity(
                  opacity: 0.1,
                  child: Container(
                    width: isLandscape ? 80 : responsive.sp(120),
                    height: isLandscape ? 80 : responsive.sp(120),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ),
              // Positioned(
              //   bottom: -40,
              //   left: -40,
              //   child: Opacity(
              //     opacity: 0.08,
              //     child: Container(
              //       width: isLandscape ? 100 : responsive.sp(140),
              //       height: isLandscape ? 100 : responsive.sp(140),
              //       decoration: BoxDecoration(
              //         shape: BoxShape.circle,
              //         border: Border.all(color: Colors.white, width: 2),
              //       ),
              //     ),
              //   ),
              // ),
              // Stars
              Positioned(
                top: 20,
                left: 20,
                child: Icon(
                  FlutterIslamicIcons.crescentMoon,
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.6),
                  size: isLandscape ? 12 : responsive.iconSize(16),
                ),
              ),

              // Main content
              Center(
                child: Padding(
                  padding: EdgeInsets.all(
                    // Much smaller padding in landscape
                    isLandscape ? 16 : responsive.sp(24),
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: isLandscape ? 4 : responsive.sp(16)),
                      // Mosque icon
                      Container(
                        padding: EdgeInsets.all(
                          isLandscape ? 10 : responsive.sp(16),
                        ),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.15),
                          border: Border.all(
                            color: const Color(
                              0xFFD4AF37,
                            ).withValues(alpha: 0.5),
                            width: 2,
                          ),
                        ),
                        child: SvgPicture.asset(
                          "assets/svgs/mosque-svgrepo-com.svg",
                          // Smaller icon in landscape
                          height: isLandscape ? 28 : responsive.sp(40),
                          width: isLandscape ? 28 : responsive.sp(40),
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      SizedBox(height: isLandscape ? 8 : responsive.sp(16)),

                      // "Next Prayer" label
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isLandscape ? 10 : responsive.sp(16),
                          vertical: isLandscape ? 4 : responsive.sp(6),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(
                            responsive.radius(20),
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          'prayer_next'.tr().toUpperCase(),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: isLandscape ? 9 : responsive.fontSize(11),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      SizedBox(height: isLandscape ? 8 : responsive.sp(12)),

                      // Prayer name
                      Text(
                        nextPrayer.name,
                        style: TextStyle(
                          color: Colors.white,
                          // Drastically reduced font size for landscape
                          fontSize: isLandscape ? 20 : responsive.fontSize(28),
                          fontWeight: FontWeight.bold,
                          fontFamily: 'IBM Plex Sans Arabic',
                        ),
                      ),
                      SizedBox(height: isLandscape ? 4 : responsive.sp(8)),

                      // Time display
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _formatTime12Hour(
                                  nextPrayer.time,
                                  localize: true,
                                ),
                                style: TextStyle(
                                  color: Colors.white,
                                  // Smaller time font
                                  fontSize: isLandscape
                                      ? 22
                                      : responsive.fontSize(28),
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'monospace',
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.3,
                                      ),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: isLandscape ? 8 : responsive.sp(12)),

                      // Countdown badge
                      Container(
                        constraints: BoxConstraints(
                          maxWidth: responsive.sp(200),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: isLandscape ? 12 : responsive.sp(16),
                          vertical: isLandscape ? 4 : responsive.sp(8),
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFFD4AF37).withValues(alpha: 0.3),
                              const Color(0xFFD4AF37).withValues(alpha: 0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(
                            responsive.radius(30),
                          ),
                          border: Border.all(
                            color: const Color(
                              0xFFD4AF37,
                            ).withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              FlutterIslamicIcons.ramadan,
                              color: const Color(0xFFD4AF37),
                              size: isLandscape ? 12 : responsive.iconSize(16),
                            ),
                            SizedBox(width: responsive.sp(6)),
                            Flexible(
                              child: ValueListenableBuilder<String>(
                                valueListenable: _countdown,
                                builder: (context, remaining, _) => Text(
                                  '${'prayer_in'.tr()} $remaining',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isLandscape
                                        ? 10
                                        : responsive.fontSize(12),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Spiritual hadith - only show in portrait
                      if (!isLandscape) ...[
                        SizedBox(height: responsive.sp(16)),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: responsive.sp(16),
                            vertical: responsive.sp(12),
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(
                              responsive.radius(16),
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                FlutterIslamicIcons.quran,
                                color: const Color(
                                  0xFFD4AF37,
                                ).withValues(alpha: 0.8),
                                size: responsive.iconSize(20),
                              ),
                              SizedBox(width: responsive.sp(8)),
                              Expanded(
                                child: Text(
                                  // Show Friday hadith if it's Friday and next prayer is Dhuhr/Jumuah
                                  (DateTime.now().weekday == DateTime.friday &&
                                          (nextPrayer.key == 'prayer_dhuhr' ||
                                              nextPrayer.key ==
                                                  'prayer_jumuah'))
                                      ? 'prayer_friday_hadith'.tr()
                                      : '${nextPrayer.key}_hadith'.tr(),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: responsive.fontSize(12),
                                    fontStyle: FontStyle.italic,
                                    height: 1.4,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      SizedBox(height: isLandscape ? 8 : responsive.sp(8)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Commented out unused method - keeping for future use
  // Widget _buildErrorCard(bool isDark, Responsive responsive) {
  //   // Add null check to prevent platform exception
  //   if (_error == null) {
  //     return const SizedBox.shrink();
  //   }

  //   return Container(
  //     padding: EdgeInsets.all(responsive.sp(16)),
  //     decoration: BoxDecoration(
  //       color: isDark
  //           ? const Color(0xFF7F1D1D).withAlpha(51)
  //           : const Color(0xFFFEF2F2),
  //       borderRadius: BorderRadius.circular(responsive.radius(16)),
  //       border: Border.all(
  //         color: isDark ? const Color(0xFF991B1B) : const Color(0xFFFECACA),
  //       ),
  //     ),
  //     child: Column(
  //       children: [
  //         Text(
  //           _error!,
  //           style: TextStyle(
  //             color: isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C),
  //             fontSize: responsive.fontSize(14),
  //           ),
  //           textAlign: TextAlign.center,
  //         ),
  //         SizedBox(height: responsive.sp(12)),
  //         ElevatedButton(
  //           onPressed: _loadPrayerTimes,
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: isDark
  //                 ? const Color(0xFF991B1B)
  //                 : Colors.red.shade100,
  //             foregroundColor: isDark
  //                 ? const Color(0xFFFCA5A5)
  //                 : const Color(0xFFB91C1C),
  //           ),
  //           child: Text('common.retry'.tr()),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildLoadingCard(bool isDark, Responsive responsive) {
    return Container(
      padding: EdgeInsets.all(responsive.sp(24)),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withAlpha(13)
            : Colors.white.withAlpha(179),
        borderRadius: BorderRadius.circular(responsive.radius(16)),
      ),
      child: Column(
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
          ),
          SizedBox(height: responsive.sp(16)),
          Text(
            'prayer_loading'.tr(),
            style: TextStyle(
              color: isDark ? Colors.white70 : Colors.black54,
              fontSize: responsive.fontSize(14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerTimesList(bool isDark, Responsive responsive) {
    return Column(
      children: prayers.asMap().entries.map((entry) {
        final index = entry.key;
        final prayer = entry.value;
        final status = _getPrayerStatus(prayer.name, prayer.time);
        final isLandscape = responsive.isLandscape;

        return SlideTransition(
          position:
              Tween<Offset>(
                begin: const Offset(-0.2, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(
                    0.3 + (index * 0.1),
                    1.0,
                    curve: Curves.easeOut,
                  ),
                ),
              ),
          child: Padding(
            // Reduced spacing in landscape
            padding: EdgeInsets.only(
              bottom: isLandscape ? 8 : responsive.sp(12),
            ),
            child: GestureDetector(
              onTap: () =>
                  _showPrayerBenefitDialog(prayer, status, isDark, responsive),
              child: _buildPrayerCard(prayer, status, isDark, responsive),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPrayerCard(
    PrayerListItem prayer,
    PrayerStatus status,
    bool isDark,
    Responsive responsive,
  ) {
    final isNext = status == PrayerStatus.next;
    final isPassed = status == PrayerStatus.passed;
    final isLandscape = responsive.isLandscape;

    // Islamic-styled prayer tile
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLandscape ? 12 : responsive.sp(16),
        vertical: isLandscape ? 8 : responsive.sp(14),
      ),
      decoration: BoxDecoration(
        gradient: isNext
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        const Color(0xFF064E3B).withValues(alpha: 0.6),
                        const Color(0xFF065F46).withValues(alpha: 0.4),
                      ]
                    : [const Color(0xFFD1FAE5), const Color(0xFFECFDF5)],
              )
            : null,
        color: isNext
            ? null
            : isPassed
            ? (isDark
                  ? Colors.white.withValues(alpha: 0.03)
                  : Colors.grey.shade100.withValues(alpha: 0.7))
            : (isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.white.withValues(alpha: 0.8)),
        borderRadius: BorderRadius.circular(responsive.radius(16)),
        border: Border.all(
          color: isNext
              ? (isDark
                    ? const Color(0xFFD4AF37).withValues(alpha: 0.5)
                    : const Color(0xFF10B981))
              : isPassed
              ? (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.grey.shade300)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.shade200),
          width: isNext ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // Prayer icon with ornament
          Stack(
            children: [
              Container(
                width: isLandscape ? 36 : responsive.sp(50),
                height: isLandscape ? 36 : responsive.sp(50),
                decoration: BoxDecoration(
                  gradient: isNext
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF059669), Color(0xFF10B981)],
                        )
                      : isPassed
                      ? LinearGradient(
                          colors: isDark
                              ? [Colors.grey.shade800, Colors.grey.shade700]
                              : [Colors.grey.shade300, Colors.grey.shade200],
                        )
                      : LinearGradient(
                          colors: isDark
                              ? [
                                  Colors.white.withValues(alpha: 0.1),
                                  Colors.white.withValues(alpha: 0.05),
                                ]
                              : [Colors.grey.shade200, Colors.grey.shade100],
                        ),
                  borderRadius: BorderRadius.circular(responsive.radius(14)),
                  border: Border.all(
                    color: isNext
                        ? const Color(0xFFD4AF37).withValues(alpha: 0.5)
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  prayer.icon,
                  color: isNext
                      ? Colors.white
                      : isPassed
                      ? (isDark ? Colors.grey.shade500 : Colors.grey.shade500)
                      : (isDark ? Colors.white60 : Colors.grey.shade600),
                  size: isLandscape ? 20 : responsive.iconSize(24),
                ),
              ),
              if (isPassed)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    padding: EdgeInsets.all(isLandscape ? 2 : responsive.sp(3)),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.grey.shade700
                          : Colors.grey.shade400,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      FlutterIslamicIcons.mosque,
                      color: Colors.white,
                      size: isLandscape ? 8 : responsive.iconSize(10),
                    ),
                  ),
                ),
              if (isNext)
                Positioned(
                  right: -3,
                  top: -3,
                  child: Container(
                    width: isLandscape ? 10 : responsive.sp(14),
                    height: isLandscape ? 10 : responsive.sp(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? const Color(0xFF064E3B) : Colors.white,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(width: isLandscape ? 12 : responsive.sp(16)),

          // Prayer name and description
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prayer.name,
                  style: TextStyle(
                    fontWeight: isNext ? FontWeight.bold : FontWeight.w600,
                    // Smaller font in landscape
                    fontSize: isNext
                        ? (isLandscape ? 16 : responsive.fontSize(18))
                        : (isLandscape ? 14 : responsive.fontSize(16)),
                    fontFamily: 'IBM Plex Sans Arabic',
                    color: isNext
                        ? (isDark
                              ? const Color(0xFF6EE7B7)
                              : const Color(0xFF065F46))
                        : isPassed
                        ? (isDark ? Colors.grey.shade500 : Colors.grey.shade600)
                        : (isDark ? Colors.white : Colors.black87),
                  ),
                ),
                SizedBox(height: responsive.sp(2)),
                Text(
                  prayer.description,
                  style: TextStyle(
                    fontSize: isLandscape ? 10 : responsive.fontSize(12),
                    color: isPassed
                        ? (isDark ? Colors.grey.shade600 : Colors.grey.shade500)
                        : (isDark ? Colors.white54 : Colors.grey.shade600),
                  ),
                ),
              ],
            ),
          ),

          // Time and status
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: isNext
                    ? EdgeInsets.symmetric(
                        horizontal: isLandscape ? 8 : responsive.sp(12),
                        vertical: isLandscape ? 4 : responsive.sp(6),
                      )
                    : EdgeInsets.zero,
                decoration: isNext
                    ? BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFFD4AF37).withValues(alpha: 0.2),
                            const Color(0xFFD4AF37).withValues(alpha: 0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(
                          responsive.radius(12),
                        ),
                        border: Border.all(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.3),
                        ),
                      )
                    : null,
                child: Text(
                  _formatTime12Hour(prayer.time, localize: true),
                  style: TextStyle(
                    // Smaller font in landscape
                    fontSize: isNext
                        ? (isLandscape ? 16 : responsive.fontSize(20))
                        : (isLandscape ? 14 : responsive.fontSize(17)),
                    fontWeight: isNext ? FontWeight.bold : FontWeight.w600,
                    fontFamily: 'monospace',
                    color: isNext
                        ? (isDark
                              ? const Color(0xFFD4AF37)
                              : const Color(0xFF047857))
                        : isPassed
                        ? (isDark ? Colors.grey.shade600 : Colors.grey.shade500)
                        : (isDark ? Colors.white70 : Colors.black87),
                    // decoration: isPassed ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              SizedBox(height: isLandscape ? 4 : responsive.sp(6)),

              // Status badge
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isLandscape ? 8 : responsive.sp(10),
                  vertical: isLandscape ? 2 : responsive.sp(4),
                ),
                decoration: BoxDecoration(
                  gradient: isNext
                      ? const LinearGradient(
                          colors: [Color(0xFF059669), Color(0xFF10B981)],
                        )
                      : null,
                  color: isNext
                      ? null
                      : isPassed
                      ? (isDark
                            ? Colors.grey.shade800.withValues(alpha: 0.5)
                            : Colors.grey.shade200)
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.grey.shade100),
                  borderRadius: BorderRadius.circular(responsive.radius(20)),
                  border: isNext
                      ? Border.all(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.5),
                        )
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isNext) ...[
                      Icon(
                        FlutterIslamicIcons.ramadan,
                        color: Colors.white,
                        size: isLandscape ? 10 : responsive.iconSize(12),
                      ),
                      SizedBox(width: responsive.sp(4)),
                    ] else if (isPassed) ...[
                      Icon(
                        FlutterIslamicIcons.mosque,
                        color: isDark
                            ? Colors.grey.shade500
                            : Colors.grey.shade600,
                        size: isLandscape ? 10 : responsive.iconSize(12),
                      ),
                      SizedBox(width: responsive.sp(4)),
                    ],
                    Text(
                      isNext
                          ? 'prayer_next'.tr()
                          : isPassed
                          ? 'prayer_passed'.tr()
                          : 'prayer_upcoming'.tr(),
                      style: TextStyle(
                        fontSize: isLandscape ? 9 : responsive.fontSize(10),
                        fontWeight: FontWeight.w600,
                        color: isNext
                            ? Colors.white
                            : isPassed
                            ? (isDark
                                  ? Colors.grey.shade500
                                  : Colors.grey.shade600)
                            : (isDark ? Colors.white38 : Colors.grey.shade500),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (prayer.key != 'prayer_last_third') ...[
            SizedBox(width: isLandscape ? 8 : responsive.sp(12)),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _editPrayerTime(prayer),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Icon(
                      Icons.edit_rounded,
                      size: isLandscape ? 16 : responsive.iconSize(18),
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                ),
                if (prayer.isCustomized) ...[
                  SizedBox(height: responsive.sp(4)),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _resetPrayerTime(prayer.key),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.restore_rounded,
                        size: isLandscape ? 16 : responsive.iconSize(18),
                        color: Colors.redAccent.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showPrayerBenefitDialog(
    PrayerListItem prayer,
    PrayerStatus status,
    bool isDark,
    Responsive responsive,
  ) {
    // Skip if it's sunrise (not technically a prayer in this context)
    if (prayer.key == 'prayer_sunrise') return;

    const goldAccent = Color(0xFFD4AF37);
    const primaryGreen = Color(0xFF10B981);

    String stateMessage = '';
    switch (status) {
      case PrayerStatus.passed:
        stateMessage = 'prayer_state_missed'.tr();
        break;
      case PrayerStatus.next:
        stateMessage = 'prayer_state_next'.tr();
        break;
      case PrayerStatus.upcoming:
        stateMessage = 'prayer_state_future'.tr();
        break;
    }

    showDialog(
      context: context,
      builder: (context) {
        final size = MediaQuery.of(context).size;
        final isDialogLandscape = size.width > size.height;

        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: isDialogLandscape ? 500 : 400,
              maxHeight: isDialogLandscape
                  ? size.height * 0.85
                  : size.height * 0.7,
            ),
            padding: EdgeInsets.all(isDialogLandscape ? 16 : responsive.sp(24)),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : Colors.white,
              borderRadius: BorderRadius.circular(responsive.radius(24)),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : primaryGreen.withValues(alpha: 0.1),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prayer.name,
                              style: TextStyle(
                                fontSize: isDialogLandscape
                                    ? 18
                                    : responsive.fontSize(22),
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : primaryGreen,
                              ),
                            ),
                            Text(
                              _formatTime12Hour(prayer.time, localize: true),
                              style: TextStyle(
                                fontSize: isDialogLandscape
                                    ? 12
                                    : responsive.fontSize(14),
                                color: isDark ? Colors.white38 : Colors.black38,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close,
                          size: isDialogLandscape
                              ? 18
                              : responsive.iconSize(20),
                        ),
                        color: isDark ? Colors.white30 : Colors.black26,
                      ),
                    ],
                  ),
                  Divider(
                    height: isDialogLandscape ? 20 : responsive.sp(32),
                    color: isDark
                        ? Colors.white10
                        : Colors.black.withValues(alpha: 0.05),
                  ),

                  // Benefit
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(
                      isDialogLandscape ? 12 : responsive.sp(16),
                    ),
                    decoration: BoxDecoration(
                      color: primaryGreen.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(
                        responsive.radius(12),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${prayer.key}_benefit'.tr(),
                          style: TextStyle(
                            fontSize: isDialogLandscape
                                ? 12
                                : responsive.fontSize(14),
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white70 : Colors.black87,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: isDialogLandscape ? 12 : responsive.sp(20)),

                  // Hadith
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            FlutterIslamicIcons.quran,
                            color: goldAccent,
                            size: isDialogLandscape ? 16 : 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'prayer_hadith'.tr(),
                            style: TextStyle(
                              fontSize: isDialogLandscape
                                  ? 10
                                  : responsive.fontSize(12),
                              fontWeight: FontWeight.bold,
                              color: goldAccent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        // Show Friday hadith if it's Friday and prayer is Dhuhr/Jumuah
                        (DateTime.now().weekday == DateTime.friday &&
                                (prayer.key == 'prayer_dhuhr' ||
                                    prayer.key == 'prayer_jumuah'))
                            ? 'prayer_friday_hadith'.tr()
                            : '${prayer.key}_hadith'.tr(),
                        style: TextStyle(
                          fontSize: isDialogLandscape
                              ? 12
                              : responsive.fontSize(14),
                          fontStyle: FontStyle.italic,
                          color: isDark ? Colors.white60 : Colors.black54,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        // Show Friday hadith source if it's Friday and prayer is Dhuhr/Jumuah
                        (DateTime.now().weekday == DateTime.friday &&
                                (prayer.key == 'prayer_dhuhr' ||
                                    prayer.key == 'prayer_jumuah'))
                            ? '${'prayer_hadith_source'.tr()}: ${'prayer_friday_hadith_source'.tr()}'
                            : '${'prayer_hadith_source'.tr()}: ${'${prayer.key}_source'.tr()}',
                        style: TextStyle(
                          fontSize: isDialogLandscape
                              ? 9
                              : responsive.fontSize(10),
                          color: isDark ? Colors.white24 : Colors.black26,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: isDialogLandscape ? 12 : responsive.sp(20)),

                  // State Message
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDialogLandscape ? 10 : responsive.sp(12),
                      vertical: isDialogLandscape ? 6 : responsive.sp(8),
                    ),
                    decoration: BoxDecoration(
                      color: goldAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(responsive.radius(8)),
                      border: Border.all(
                        color: goldAccent.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      stateMessage,
                      style: TextStyle(
                        fontSize: isDialogLandscape
                            ? 10
                            : responsive.fontSize(12),
                        color: isDark
                            ? goldAccent.withValues(alpha: 0.8)
                            : Colors.brown,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuoteCard(bool isDark, Responsive responsive) {
    final isLandscape = responsive.isLandscape;
    final primaryGreen = isDark
        ? const Color(0xFF10B981)
        : const Color(0xFF047857);
    const goldAccent = Color(0xFFD4AF37);

    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _animationController,
              curve: const Interval(0, 1.0, curve: Curves.easeOut),
            ),
          ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isLandscape ? 12 : responsive.sp(24),
          vertical: isLandscape ? 12 : responsive.sp(28),
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    primaryGreen.withValues(alpha: 0.15),
                    const Color(0xFF065F46).withValues(alpha: 0.20),
                    primaryGreen.withValues(alpha: 0.10),
                  ]
                : [
                    const Color(0xFFECFDF5),
                    const Color(0xFFD1FAE5),
                    const Color(0xFFECFDF5),
                  ],
          ),
          borderRadius: BorderRadius.circular(responsive.radius(20)),
          border: Border.all(
            color: isDark
                ? goldAccent.withValues(alpha: 0.2)
                : primaryGreen.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  FlutterIslamicIcons.mosque,
                  size: isLandscape ? 20 : responsive.iconSize(28),
                  color: isDark
                      ? goldAccent
                      : goldAccent.withValues(alpha: 0.9),
                ),
              ],
            ),
            SizedBox(height: isLandscape ? 6 : responsive.sp(20)),
            Text(
              'prayer_quote_verse'.tr(),
              style: TextStyle(
                fontSize: isLandscape ? 13 : responsive.fontSize(15),
                fontStyle: FontStyle.italic,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.85)
                    : Colors.black87,
                height: 1.6,
                letterSpacing: 0.2,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
