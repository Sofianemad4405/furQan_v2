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
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: responsive.sp(32)),
              child: Container(
                padding: EdgeInsets.all(responsive.sp(32)),
                decoration: BoxDecoration(
                  color: isDark
                      ? FurqanColors.nightRaised.withValues(alpha: 0.8)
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
                        fontFamily: isArabic ? FurqanType.arabicFamily : null,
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
                        fontFamily: isArabic ? FurqanType.arabicFamily : null,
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
                                ? FurqanType.arabicFamily
                                : null,
                            fontSize: responsive.fontSize(16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: FurqanColors.emerald,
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
                        fontFamily: FurqanType.arabicFamily,
                        fontSize: responsive.fontSize(14),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: FurqanColors.emerald,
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
                          const SizedBox(height: FurqanSpace.md),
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
                          const SizedBox(height: FurqanSpace.md),
                          if (_nextPrayer != null)
                            PrayerSummary(
                              animation: _animationController,
                              countdown: _countdown,
                              nextPrayer: _nextPrayer!,
                              target: _nextTarget!,
                            ),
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
                                    PrayerList(
                                      animation: _animationController,
                                      prayers: prayers,
                                      nextKey: _todayNextKey,
                                      onEdit: _editPrayerTime,
                                      onReset: _resetPrayerTime,
                                    ),
                                    const SizedBox(height: FurqanSpace.md),
                                    PrayerQuote(
                                      animation: _animationController,
                                    ),
                                    const SizedBox(height: FurqanSpace.md),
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
                        PrayerSummary(
                          animation: _animationController,
                          countdown: _countdown,
                          nextPrayer: _nextPrayer!,
                          target: _nextTarget!,
                        ),
                        VGap(responsive.sp(16)),
                      ],
                      if (_isLoading && _prayerTimes == null) ...[
                        const PrayerLoadingCard(),
                        VGap(responsive.sp(16)),
                      ],
                      if (_prayerTimes != null) ...[
                        PrayerList(
                          animation: _animationController,
                          prayers: prayers,
                          nextKey: _todayNextKey,
                          onEdit: _editPrayerTime,
                          onReset: _resetPrayerTime,
                        ),
                        VGap(responsive.sp(24)),
                        PrayerQuote(animation: _animationController),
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

    final back = AppBackButton(
      onPressed: () => Navigator.of(context).pop(),
      size: isLandscape ? 20 : responsive.iconSize(22),
      color: isDark ? const Color(0xFF6EE7B7) : FurqanColors.emeraldInk,
    );
    final title = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        'navigation_prayer_times'.tr(),
        style: TextStyle(
          // Landscape: Fixed small size
          fontSize: isLandscape ? 18 : responsive.fontSize(24),
          fontWeight: FontWeight.bold,
          color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF065F46),
        ),
      ),
    );
    final actions = <Widget>[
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
                      : FurqanColors.emeraldInk.withValues(alpha: 0.5))
                : (isDark ? const Color(0xFF6EE7B7) : FurqanColors.emeraldInk),
          ),
        ),
        tooltip: 'prayer_tooltip_use_current_location'.tr(),
      ),
      IconButton(
        onPressed: _isLoading ? null : _showSearchDialog,
        icon: Icon(
          Icons.search_rounded,
          size: isLandscape ? 22 : responsive.iconSize(24),
          color: isDark ? const Color(0xFF6EE7B7) : FurqanColors.emeraldInk,
        ),
        tooltip: 'prayer_tooltip_search_location'.tr(),
      ),
      IconButton(
        onPressed: userPosition == null || _isLoading
            ? null
            : _setCurrentLocationAsDefault,
        icon: Icon(
          Icons.push_pin,
          size: isLandscape ? 22 : responsive.iconSize(24),
          color: isDark ? const Color(0xFF6EE7B7) : FurqanColors.emeraldInk,
        ),
        tooltip: 'prayer_tooltip_set_default_location'.tr(),
      ),
    ];
    return FadeTransition(
      opacity: _animationController,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact =
              constraints.maxWidth <
              4 * kMinInteractiveDimension +
                  MediaQuery.textScalerOf(context).scale(110);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  back,
                  Expanded(child: title),
                  if (!compact) ...actions,
                ],
              ),
              Text(
                '${'common_today'.tr()} • ${DateFormat('EEEE, MMMM d', context.locale.toString()).format(DateTime.now())}',
                style: TextStyle(
                  fontSize: isLandscape ? 12 : responsive.fontSize(14),
                  color: isDark
                      ? const Color(0xFF34D399)
                      : FurqanColors.emerald,
                ),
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
                        : FurqanColors.emerald.withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),

              if (compact) Wrap(children: actions),
            ],
          );
        },
      ),
    );
  }

}
