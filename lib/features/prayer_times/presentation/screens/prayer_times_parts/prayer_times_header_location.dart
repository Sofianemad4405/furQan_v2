part of '../prayer_times_screen.dart';

extension _PrayerTimesHeaderLocation on _PrayerTimesScreenState {
  /// Build the empty state when location permission is not granted
  Widget _buildNoPermissionState(
    bool isDark,
    Responsive responsive,
    bool isArabic,
  ) {
    return Column(
      children: [
        // Fixed header at top
        Padding(
          padding: EdgeInsets.all(responsive.sp(24)),
          child: _buildHeader(isDark, responsive),
        ),
        // Centered empty state card
        Expanded(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: responsive.sp(32)),
              child: Container(
                padding: EdgeInsets.all(responsive.sp(32)),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E293B).withValues(alpha: 0.8)
                      : Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(responsive.radius(24)),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.grey.shade200,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Location icon with decorative background
                    Container(
                      width: responsive.sp(80),
                      height: responsive.sp(80),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFEF3C7),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        FlutterIslamicIcons.locationMosque,
                        size: responsive.iconSize(40),
                        color: const Color(0xFFD97706),
                      ),
                    ),
                    VGap(responsive.sp(24)),
                    // Title
                    Text(
                      'prayer_location_required'.tr(),
                      style: TextStyle(
                        fontSize: responsive.fontSize(20),
                        fontWeight: FontWeight.bold,
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    VGap(responsive.sp(12)),
                    // Description
                    Text(
                      'prayer_location_required_desc'.tr(),
                      style: TextStyle(
                        fontSize: responsive.fontSize(14),
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                        color: isDark ? Colors.white60 : Colors.black54,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    VGap(responsive.sp(32)),
                    // Enable Location button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _requestLocationPermission,
                        icon: Icon(
                          FlutterIslamicIcons.mosque,
                          size: responsive.iconSize(20),
                        ),
                        label: Text(
                          'prayer_enable_location'.tr(),
                          style: TextStyle(
                            fontFamily: isArabic
                                ? 'IBM Plex Sans Arabic'
                                : null,
                            fontSize: responsive.fontSize(16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF059669),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: responsive.sp(24),
                            vertical: responsive.sp(16),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              responsive.radius(16),
                            ),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Build the main content when location permission is granted
  Widget _buildMainContent(
    bool isDark,
    Responsive responsive,
    bool hasLocation,
    bool isArabic,
  ) {
    return BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
      // Only rebuild when state type changes
      buildWhen: (previous, current) =>
          previous.runtimeType != current.runtimeType,
      builder: (context, state) {
        if (state is PrayerTimesLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is PrayerTimesError) {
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
                      FlutterIslamicIcons.mosque,
                      size: responsive.iconSize(64),
                      color: Colors.redAccent,
                    ),
                  ),
                  VGap(responsive.sp(24)),
                  Text(
                    'errors_network'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: responsive.fontSize(18),
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  VGap(responsive.sp(12)),
                  Text(
                    'errors_try_again'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: responsive.fontSize(14),
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                  VGap(responsive.sp(32)),
                  ElevatedButton.icon(
                    onPressed: () {
                      _loadCoordinates();
                      _loadAddress();
                      _loadPrayerTimes();
                    },
                    icon: Icon(
                      FlutterIslamicIcons.quran,
                      size: responsive.iconSize(20),
                    ),
                    label: Text(
                      'common_retry'.tr(),
                      style: TextStyle(
                        fontFamily: "IBM Plex Sans Arabic",
                        fontSize: responsive.fontSize(14),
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
                        borderRadius: BorderRadius.circular(
                          responsive.radius(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        if (state is PrayerTimesLoaded) {
          // If location is not available, show header at top and big unavailable card
          if (!hasLocation) {
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(responsive.sp(24)),
                  child: _buildHeader(isDark, responsive),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(responsive.sp(24)),
                      child: _buildLocationUnavailableCard(isDark, responsive),
                    ),
                  ),
                ),
              ],
            );
          }

          // If location is available, show everything
          final isLandscape = responsive.isLandscape;

          if (isLandscape) {
            // LANDSCAPE LAYOUT - Compact & Fixed
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 8.0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left column - Summary
                  Expanded(
                    flex: 5, // Slightly less width for summary
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildHeader(isDark, responsive),
                          const SizedBox(height: 12),
                          if (_prayerTimes != null) ...[
                            _buildLocationCard(
                              isDark,
                              state.prayerResponseEntity.timezone,
                              responsive,
                            ),
                            const SizedBox(height: 10),
                            _buildQiblaButton(isDark, responsive),
                            const SizedBox(height: 10),
                            //  _buildMosqueFinderButton(isDark, responsive),
                          ],
                          const SizedBox(height: 12),
                          if (_nextPrayer != null)
                            _buildNextPrayerCard(isDark, responsive),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  // Right column - Prayer Times List & Quote
                  Expanded(
                    flex: 6, // Slightly more width for list
                    child: _prayerTimes != null
                        ? Column(
                            children: [
                              Expanded(
                                child: ListView(
                                  padding: EdgeInsets.zero,
                                  children: [
                                    _buildPrayerTimesList(isDark, responsive),
                                    const SizedBox(height: 12),
                                    _buildQuoteCard(isDark, responsive),
                                    const SizedBox(height: 12),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            );
          }

          // PORTRAIT LAYOUT
          return Padding(
            padding: EdgeInsets.all(responsive.sp(24)),
            child: Column(
              children: [
                _buildHeader(isDark, responsive),
                VGap(responsive.sp(24)),
                Expanded(
                  child: ListView(
                    children: [
                      if (_prayerTimes != null) ...[
                        _buildLocationCard(
                          isDark,
                          state.prayerResponseEntity.timezone,
                          responsive,
                        ),
                        VGap(responsive.sp(12)),
                        _buildQiblaButton(isDark, responsive),
                        VGap(responsive.sp(12)),
                        // _buildMosqueFinderButton(isDark, responsive),
                        VGap(responsive.sp(16)),
                      ],
                      if (_nextPrayer != null) ...[
                        _buildNextPrayerCard(isDark, responsive),
                        VGap(responsive.sp(16)),
                      ],
                      if (_isLoading && _prayerTimes == null) ...[
                        _buildLoadingCard(isDark, responsive),
                        VGap(responsive.sp(16)),
                      ],
                      if (_prayerTimes != null) ...[
                        _buildPrayerTimesList(isDark, responsive),
                        VGap(responsive.sp(24)),
                        _buildQuoteCard(isDark, responsive),
                      ],
                      VGap(responsive.sp(100)),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildHeader(bool isDark, Responsive responsive) {
    final isLandscape = responsive.isLandscape;
    final isArabic = context.locale.languageCode == 'ar';

    // Get Hijri date from prayer times if available
    String hijriDateStr = '';
    if (_prayerTimes != null && _prayerTimes!.date.hijriDay != null) {
      hijriDateStr = _prayerTimes!.date.getFormattedHijriDate(
        isArabic: isArabic,
      );
    }

    return FadeTransition(
      opacity: _animationController,
      child: Row(
        children: [
          AppBackButton(
            onPressed: () => Navigator.of(context).pop(),
            size: isLandscape ? 20 : responsive.iconSize(22),
            color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    'navigation_prayer_times'.tr(),
                    style: TextStyle(
                      // Landscape: Fixed small size
                      fontSize: isLandscape ? 18 : responsive.fontSize(24),
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? const Color(0xFF6EE7B7)
                          : const Color(0xFF065F46),
                    ),
                  ),
                ),
                Text(
                  '${'common_today'.tr()} • ${DateFormat('EEEE, MMMM d', context.locale.toString()).format(DateTime.now())}',
                  style: TextStyle(
                    fontSize: isLandscape ? 12 : responsive.fontSize(14),
                    color: isDark
                        ? const Color(0xFF34D399)
                        : const Color(0xFF059669),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (hijriDateStr.isNotEmpty)
                  Text(
                    hijriDateStr,
                    style: TextStyle(
                      fontSize: isLandscape ? 11 : responsive.fontSize(13),
                      color: isDark
                          // ignore: deprecated_member_use
                          ? const Color(0xFF34D399).withOpacity(0.8)
                          // ignore: deprecated_member_use
                          : const Color(0xFF059669).withOpacity(0.8),
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: _isLoading ? null : _backToCurrentLocation,
            icon: RotationTransition(
              turns: _locationSpinController,
              child: Icon(
                Icons.my_location_rounded,
                size: isLandscape ? 22 : responsive.iconSize(24),
                color: _isLoading
                    ? (isDark
                          ? const Color(0xFF6EE7B7).withValues(alpha: 0.5)
                          : const Color(0xFF047857).withValues(alpha: 0.5))
                    : (isDark
                          ? const Color(0xFF6EE7B7)
                          : const Color(0xFF047857)),
              ),
            ),
            tooltip: 'prayer_tooltip_use_current_location'.tr(),
          ),
          IconButton(
            onPressed: _showSearchDialog,
            icon: Icon(
              Icons.search_rounded,
              size: isLandscape ? 22 : responsive.iconSize(24),
              color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857),
            ),
            tooltip: 'prayer_tooltip_search_location'.tr(),
          ),
          IconButton(
            onPressed: _setCurrentLocationAsDefault,
            icon: Icon(
              Icons.push_pin,
              size: isLandscape ? 22 : responsive.iconSize(24),
              color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857),
            ),
            tooltip: 'prayer_tooltip_set_default_location'.tr(),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard(
    bool isDark,
    String timezone,
    Responsive responsive,
  ) {
    final isLandscape = responsive.isLandscape;
    final bool hasLocation =
        _userAddress != null &&
        _userAddress!.isNotEmpty &&
        _userAddress!.first != null &&
        _userAddress!.first!.trim().isNotEmpty;

    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _animationController,
              curve: const Interval(0, 1.0, curve: Curves.easeOut),
            ),
          ),
      child: Container(
        // Compact padding in landscape
        padding: EdgeInsets.symmetric(
          horizontal: isLandscape ? 12 : responsive.sp(20),
          vertical: isLandscape ? 8 : responsive.sp(16),
        ),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasLocation
                ? (isDark
                      ? const Color(0xFF10B981).withValues(alpha: 0.3)
                      : const Color(0xFF10B981).withValues(alpha: 0.2))
                : (isDark
                      ? const Color(0xFFF59E0B).withValues(alpha: 0.3)
                      : const Color(0xFFF59E0B).withValues(alpha: 0.2)),
            width: 1.5,
          ),
        ),
        child: hasLocation
            ? Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(
                      isLandscape ? 8 : responsive.sp(12),
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF10B981), Color(0xFF059669)],
                      ),
                      borderRadius: BorderRadius.circular(
                        responsive.radius(14),
                      ),
                    ),
                    child: Icon(
                      FlutterIslamicIcons.mosque,
                      color: Colors.white,
                      // Smaller icon in landscape
                      size: isLandscape ? 18 : responsive.iconSize(24),
                    ),
                  ),
                  SizedBox(width: isLandscape ? 12 : responsive.sp(16)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${_userAddress![0]!}${'common_comma'.tr()}${_userAddress![1]!}",
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                            // Smaller font in landscape
                            fontSize: isLandscape
                                ? 15
                                : responsive.fontSize(18),
                          ),
                        ),
                        SizedBox(height: responsive.sp(4)),
                        Row(
                          children: [
                            Icon(
                              FlutterIslamicIcons.ramadan,
                              size: isLandscape ? 12 : responsive.iconSize(14),
                              color: isDark
                                  ? const Color(0xFF6EE7B7)
                                  : const Color(0xFF059669),
                            ),
                            SizedBox(width: responsive.sp(4)),
                            Flexible(
                              child: Text(
                                timezone,
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white60
                                      : Colors.black54,
                                  fontSize: isLandscape
                                      ? 11
                                      : responsive.fontSize(13),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if ((_userAddress?.length ?? 0) > 2) ...[
                              Container(
                                margin: EdgeInsets.symmetric(
                                  horizontal: responsive.sp(8),
                                ),
                                width: 4,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white30
                                      : Colors.black26,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  _userAddress![2] ?? '',
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white60
                                        : Colors.black54,
                                    fontSize: isLandscape
                                        ? 11
                                        : responsive.fontSize(13),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.all(isLandscape ? 4 : responsive.sp(8)),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      FlutterIslamicIcons.mosque,
                      color: const Color(0xFF10B981),
                      size: isLandscape ? 16 : responsive.iconSize(20),
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(
                      isLandscape ? 8 : responsive.sp(12),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      FlutterIslamicIcons.locationMosque,
                      color: const Color(0xFFF59E0B),
                      size: isLandscape ? 18 : responsive.iconSize(24),
                    ),
                  ),
                  SizedBox(width: isLandscape ? 12 : responsive.sp(16)),
                  Expanded(
                    child: Text(
                      'prayer_location_unavailable'.tr(),
                      style: TextStyle(
                        color: isDark ? Colors.white70 : Colors.black87,
                        fontSize: isLandscape ? 14 : responsive.fontSize(16),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      await _loadCoordinates();
                      await _loadAddress();
                      _loadPrayerTimes();
                    },
                    child: Text(
                      'common_retry'.tr(),
                      style: TextStyle(
                        color: const Color(0xFFF59E0B),
                        fontWeight: FontWeight.bold,
                        fontSize: isLandscape ? 12 : responsive.fontSize(14),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  /// Build big informative card when location is unavailable
  Widget _buildLocationUnavailableCard(bool isDark, Responsive responsive) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(responsive.sp(32)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF92400E).withValues(alpha: 0.2),
                  const Color(0xFFF59E0B).withValues(alpha: 0.1),
                ]
              : [const Color(0xFFFEF3C7), const Color(0xFFFDE68A)],
        ),
        borderRadius: BorderRadius.circular(responsive.radius(24)),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon
          Container(
            padding: EdgeInsets.all(responsive.sp(20)),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              FlutterIslamicIcons.locationMosque,
              size: responsive.iconSize(64),
              color: const Color(0xFFF59E0B),
            ),
          ),
          VGap(responsive.sp(24)),
          // Title
          Text(
            'prayer_location_unavailable'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: responsive.fontSize(24),
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF92400E),
            ),
          ),
          VGap(responsive.sp(12)),
          // Description
          Text(
            'prayer_turn_on_location'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: responsive.fontSize(16),
              color: isDark ? Colors.white70 : const Color(0xFF78350F),
              height: 1.5,
            ),
          ),
          VGap(responsive.sp(32)),
          // Action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await _loadCoordinates();
                    await _loadAddress();
                    _loadPrayerTimes();
                  },
                  icon: Icon(Icons.refresh, size: responsive.iconSize(20)),
                  label: Text(
                    'common_retry'.tr(),
                    style: TextStyle(
                      fontFamily: "IBM Plex Sans Arabic",
                      fontSize: responsive.fontSize(16),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: responsive.sp(16)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        responsive.radius(16),
                      ),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
          VGap(responsive.sp(16)),
          // Info text
          Container(
            padding: EdgeInsets.all(responsive.sp(16)),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(responsive.radius(12)),
            ),
            child: Row(
              children: [
                Icon(
                  FlutterIslamicIcons.mosque,
                  size: responsive.iconSize(20),
                  color: const Color(0xFFF59E0B),
                ),
                SizedBox(width: responsive.sp(12)),
                Expanded(
                  child: Text(
                    'prayer_location_help'.tr(),
                    style: TextStyle(
                      fontSize: responsive.fontSize(14),
                      color: isDark ? Colors.white60 : const Color(0xFF78350F),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQiblaButton(bool isDark, Responsive responsive) {
    final isLandscape = responsive.isLandscape;
    final isArabic = context.locale.languageCode == 'ar';

    return GestureDetector(
      onTap: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => const QiblaScreen()));
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isLandscape ? 16 : responsive.sp(20),
          vertical: isLandscape ? 14 : responsive.sp(16),
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF064E3B), const Color(0xFF065F46)]
                : [const Color(0xFF059669), const Color(0xFF10B981)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF10B981).withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(isLandscape ? 10 : responsive.sp(12)),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(responsive.radius(12)),
              ),
              child: Icon(
                FlutterIslamicIcons.qibla,
                color: Colors.white,
                size: isLandscape ? 22 : responsive.iconSize(26),
              ),
            ),
            SizedBox(width: isLandscape ? 14 : responsive.sp(16)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'qibla_title'.tr(),
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                      fontSize: isLandscape ? 15 : responsive.fontSize(17),
                    ),
                  ),
                  SizedBox(height: responsive.sp(2)),
                  Text(
                    'qibla_subtitle'.tr(),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                      fontSize: isLandscape ? 12 : responsive.fontSize(13),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              FlutterIslamicIcons.crescentMoon,
              color: Colors.white.withValues(alpha: 0.8),
              size: isLandscape ? 16 : responsive.iconSize(18),
            ),
          ],
        ),
      ),
    );
  }

}

class _SearchLocationDialog extends StatefulWidget {
  final bool isDark;
  final Function(PlaceResult) onPlaceSelected;

  const _SearchLocationDialog({
    required this.isDark,
    required this.onPlaceSelected,
  });

  @override
  State<_SearchLocationDialog> createState() => _SearchLocationDialogState();
}

class _SearchLocationDialogState extends State<_SearchLocationDialog> {
  final TextEditingController _searchController = TextEditingController();
  List<PlaceResult> _results = [];
  bool _isLoading = false;
  String? _error;

  Future<void> _search() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await sl<PlaceSearchService>().searchPlace(query);
      if (mounted) {
        setState(() {
          _results = results;
          if (results.isEmpty) {
            _error = 'prayer_no_results_found'.tr();
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'prayer_search_failed'.tr();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = widget.isDark ? Colors.white : Colors.black87;
    final hintColor = widget.isDark ? Colors.white38 : Colors.black38;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Dialog(
      backgroundColor: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isLandscape ? 12 : 4),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: isLandscape
              ? MediaQuery.of(context).size.height * 0.8
              : MediaQuery.of(context).size.height * 0.6,
          maxWidth: isLandscape
              ? MediaQuery.of(context).size.width * 0.5
              : double.infinity,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final resultsHeight =
                  (constraints.maxHeight * (isLandscape ? 0.42 : 0.5)).clamp(
                    120.0,
                    300.0,
                  );

              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'prayer_search_location_title'.tr(),
                      style: TextStyle(
                        fontSize: isLandscape ? 16 : 18,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    SizedBox(height: isLandscape ? 10 : 16),
                    TextField(
                      controller: _searchController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'prayer_search_city_hint'.tr(),
                        hintStyle: TextStyle(color: hintColor),
                        filled: true,
                        fillColor: widget.isDark
                            ? Colors.black.withValues(alpha: 0.2)
                            : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            Icons.search,
                            color: widget.isDark
                                ? const Color(0xFF10B981)
                                : const Color(0xFF059669),
                          ),
                          onPressed: _search,
                        ),
                      ),
                      onSubmitted: (_) => _search(),
                    ),
                    SizedBox(height: isLandscape ? 8 : 12),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    if (_results.isNotEmpty)
                      SizedBox(
                        height: resultsHeight,
                        child: ListView.separated(
                          itemCount: _results.length,
                          separatorBuilder: (context, index) => Divider(
                            color: widget.isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                          itemBuilder: (context, index) {
                            final place = _results[index];
                            return ListTile(
                              title: Text(
                                place.displayName,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 14,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () {
                                widget.onPlaceSelected(place);
                                Navigator.of(context).pop();
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
