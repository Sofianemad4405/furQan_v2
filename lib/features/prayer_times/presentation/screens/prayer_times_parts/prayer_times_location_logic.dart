part of '../prayer_times_screen.dart';

extension _PrayerTimesLocationLogic on _PrayerTimesScreenState {
  /// Check if location permission is granted
  Future<void> _checkLocationPermission() async {
    if (_useDefaultLocation) {
      if (mounted) {
        _updateState(() {
          _hasLocationPermission = true;
        });
      }
      return;
    }

    final granted = await locationService.isLocationPermissionGranted();
    if (mounted) {
      _updateState(() {
        _hasLocationPermission = granted;
      });

      if (granted && userPosition != null) {
        // Load prayer times with current location only
        context.read<PrayerTimesCubit>().getPrayerTimings(
          formattedDate(),
          userPosition!.latitude,
          userPosition!.longitude,
          2,
        );
      }
      // If not granted, the UI will show _buildNoPermissionState
    }
  }

  /// Request location permission and fetch prayer times if granted
  Future<void> _requestLocationPermission() async {
    final position =
        await LocationPermissionHandler.requestPermissionWithExplanation(
          context,
        );

    if (mounted) {
      _updateState(() {
        _hasLocationPermission = position != null;
        if (position != null) {
          userPosition = position;
        }
      });

      if (position != null) {
        // Save position to cache
        await locationService.saveCachedPosition(position);
        // Load prayer times with actual location
        await _loadPrayerTimes(position: position);
        _startNextPrayerTimer();
      }
    }
  }

  Future<void> _initLocationService() async {
    final prefs = await SharedPreferences.getInstance();
    locationService = LocationService(prefs);
    _useDefaultLocation = prefs.getBool(_PrayerTimesScreenState._keyUseDefaultLocation) ?? false;

    if (_useDefaultLocation) {
      await _loadDefaultLocationData(prefs);
    } else {
      // CACHE-FIRST: Load cached address immediately to prevent UI flicker
      // This ensures the screen shows something meaningful right away
      await _loadCachedAddress(prefs);

      // THEN: Silently refresh location in the background
      _refreshAddressInBackground();
    }
  }

  Future<void> _loadDefaultLocationData(SharedPreferences prefs) async {
    final defaultLat = prefs.getDouble('default_latitude');
    final defaultLon = prefs.getDouble('default_longitude');
    final defaultCity = prefs.getString('default_city') ?? '';
    final defaultCountry = prefs.getString('default_country') ?? '';

    if (defaultLat == null || defaultLon == null) {
      _useDefaultLocation = false;
      await prefs.setBool(_PrayerTimesScreenState._keyUseDefaultLocation, false);
      await _loadCachedAddress(prefs);
      _refreshAddressInBackground();
      return;
    }

    final defaultPosition = Position(
      longitude: defaultLon,
      latitude: defaultLat,
      timestamp: DateTime.now(),
      accuracy: 0,
      altitude: 0,
      heading: 0,
      speed: 0,
      speedAccuracy: 0,
      altitudeAccuracy: 0,
      headingAccuracy: 0,
    );

    if (mounted) {
      _updateState(() {
        userPosition = defaultPosition;
        _userAddress = [defaultCity, defaultCountry];
      });
    } else {
      userPosition = defaultPosition;
      _userAddress = [defaultCity, defaultCountry];
    }
  }

  /// Load cached address from SharedPreferences for instant display
  Future<void> _loadCachedAddress(SharedPreferences prefs) async {
    final cachedCity = prefs.getString('cached_user_city');
    final cachedCountry = prefs.getString('cached_user_country');
    final cachedTimezone = prefs.getString('cached_user_timezone');

    if (cachedCity != null && cachedCity.isNotEmpty) {
      // Use cached data - no flicker!
      _updateState(() {
        _userAddress = [cachedTimezone ?? '', cachedCity, cachedCountry ?? ''];
      });
    }
    // If no cache, _userAddress stays null but we don't show error yet
    // because we're about to fetch fresh location
  }

  /// Silently refresh the address in the background without showing loading state
  Future<void> _refreshAddressInBackground() async {
    try {
      final address = await locationService.getUserAddress(context);
      if (mounted && address != null && address.length >= 2) {
        // Save to cache for next time
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_user_city', address[1] ?? '');
        if (address.length > 2) {
          await prefs.setString('cached_user_country', address[2] ?? '');
        }
        if (address.isNotEmpty) {
          await prefs.setString('cached_user_timezone', address[0] ?? '');
        }

        _updateState(() {
          _userAddress = address;
        });
      } else if (mounted && _userAddress == null) {
        // Keep it null - don't set to translated string
        // The UI will handle null properly
      }
    } catch (e) {
      log('Background location refresh failed: $e');
      // Don't show error if we have cached data - keep null
    }
  }


  /// Manual refresh triggered by user action (e.g., retry button)
  /// This DOES show loading state since user explicitly requested refresh
  Future<void> _loadAddress() async {
    if (_useDefaultLocation) {
      final prefs = await SharedPreferences.getInstance();
      final defaultCity = prefs.getString('default_city') ?? '';
      final defaultCountry = prefs.getString('default_country') ?? '';
      if (mounted) {
        _updateState(() {
          _userAddress = [defaultCity, defaultCountry];
        });
      }
      return;
    }

    _updateState(() {
      _isLoading = true;
    });
    final address = await locationService.getUserAddress(context);
    if (mounted) {
      _updateState(() {
        _userAddress = address; // Can be null
        _isLoading = false;
      });

      // Cache the result
      if (address != null && address.length >= 2) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_user_city', address[1] ?? '');
        if (address.length > 2) {
          await prefs.setString('cached_user_country', address[2] ?? '');
        }
        if (address.isNotEmpty) {
          await prefs.setString('cached_user_timezone', address[0] ?? '');
        }
      }
    }
  }

  /// Loads the user's current coordinates.
  /// Returns the Position if successful, null otherwise.
  Future<Position?> _loadCoordinates({bool forceRefresh = false}) async {
    if (_useDefaultLocation) {
      final prefs = await SharedPreferences.getInstance();
      final defaultLat = prefs.getDouble('default_latitude');
      final defaultLon = prefs.getDouble('default_longitude');

      if (defaultLat != null && defaultLon != null) {
        final defaultPosition = Position(
          longitude: defaultLon,
          latitude: defaultLat,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        );
        if (mounted) {
          _updateState(() {
            userPosition = defaultPosition;
          });
        } else {
          userPosition = defaultPosition;
        }
        return defaultPosition;
      }

      _useDefaultLocation = false;
      await prefs.setBool(_PrayerTimesScreenState._keyUseDefaultLocation, false);
    }

    try {
      // Check if location permission is already granted
      final permissionGranted = await locationService
          .isLocationPermissionGranted();

      // If permission not granted, check if we should show the dialog
      if (!permissionGranted && mounted) {
        // Check if we've already asked before (don't spam user)
        final hasAsked = await LocationPermissionHandler.hasAskedPermission();

        if (!hasAsked) {
          // First time - show the explanation dialog and get position
          // ignore: use_build_context_synchronously
          final position =
              await LocationPermissionHandler.requestPermissionWithExplanation(
                context,
              );
          if (position != null) {
            _updateState(() {
              userPosition = position;
            });
            await locationService.saveCachedPosition(position);
            return position;
          }
          return null;
        }
      }

      final position = await locationService.getCurrentLocation(
        forceRefresh: forceRefresh,
      );
      if (position != null) {
        _updateState(() {
          userPosition = position;
        });
        return position;
      } else {
        log("Could not get location - position is null");
        _updateState(() {
          userPosition = null;
        });
        return null;
      }
    } on Exception catch (e) {
      log("Error loading coordinates: $e");
      return null;
    }
  }

  /// Loads prayer times using the provided position or falls back to userPosition.
  /// If no position is available at all, the cubit will use default coordinates.
  Future<void> _loadPrayerTimes({Position? position}) async {
    try {
      _updateState(() {
        _isLoading = true;
        // _error = null; // Commented out
      });

      // Use provided position, or fall back to userPosition state
      final effectivePosition = position ?? userPosition;

      final response = await context
          .read<PrayerTimesCubit>()
          .getPrayerResponseEntity(effectivePosition);

      if (!mounted) return;

      _prayerTimes = response;

      final prefs = await SharedPreferences.getInstance();
      String getCustom(String key, String def) =>
          prefs.getString('custom_time_$key') ?? def;
      bool isCust(String key) => prefs.containsKey('custom_time_$key');

      final fajrTime = getCustom('prayer_fajr', response.timings.fajr);
      final sunriseTime = getCustom('prayer_sunrise', response.timings.sunrise);
      final dhuhrKey = DateTime.now().weekday == DateTime.friday
          ? 'prayer_jumuah'
          : 'prayer_dhuhr';
      final dhuhrTime = getCustom(dhuhrKey, response.timings.dhuhr);
      final asrTime = getCustom('prayer_asr', response.timings.asr);
      final maghribTime = getCustom('prayer_maghrib', response.timings.maghrib);
      final ishaTime = getCustom('prayer_isha', response.timings.isha);
      final lastThirdTime = _calculateLastThird(ishaTime, fajrTime);

      prayers = [
        PrayerListItem(
          'prayer_fajr',
          'prayer_fajr'.tr(),
          fajrTime,
          'prayer_dawn_prayer'.tr(),
          FlutterIslamicIcons.crescentMoon,
          isCustomized: isCust('prayer_fajr'),
        ),
        PrayerListItem(
          'prayer_sunrise',
          'prayer_sunrise'.tr(),
          sunriseTime,
          'prayer_sunrise_no_prayer'.tr(),
          FlutterIslamicIcons.ramadan,
          isCustomized: isCust('prayer_sunrise'),
        ),
        // Show Jumu'ah on Fridays, Dhuhr on other days
        PrayerListItem(
          dhuhrKey,
          dhuhrKey.tr(),
          dhuhrTime,
          DateTime.now().weekday == DateTime.friday
              ? 'prayer_friday_prayer'.tr()
              : 'prayer_midday_prayer'.tr(),
          FlutterIslamicIcons.mosque,
          isCustomized: isCust(dhuhrKey),
        ),
        PrayerListItem(
          'prayer_asr',
          'prayer_asr'.tr(),
          asrTime,
          'prayer_afternoon_prayer'.tr(),
          FlutterIslamicIcons.prayer,
          isCustomized: isCust('prayer_asr'),
        ),
        PrayerListItem(
          'prayer_maghrib',
          'prayer_maghrib'.tr(),
          maghribTime,
          'prayer_sunset_prayer'.tr(),
          FlutterIslamicIcons.crescentMoon,
          isCustomized: isCust('prayer_maghrib'),
        ),
        PrayerListItem(
          'prayer_isha',
          'prayer_isha'.tr(),
          ishaTime,
          'prayer_night_prayer'.tr(),
          FlutterIslamicIcons.crescentMoon,
          isCustomized: isCust('prayer_isha'),
        ),
        PrayerListItem(
          'prayer_last_third',
          'prayer_last_third'.tr(),
          lastThirdTime,
          '${'prayer_last_third_benefit'.tr()} — أفضل وقت للدعاء',
          FlutterIslamicIcons.lantern,
          isCustomized: false, // last third is calculated
        ),
      ];

      final isArabic = context.locale.languageCode == 'ar';

      await NotificationService().schedulePrayerNotifications(
        fajr: fajrTime,
        dhuhr: dhuhrTime,
        asr: asrTime,
        maghrib: maghribTime,
        isha: ishaTime,
        isArabic: isArabic,
      );

      _updateNextPrayer();
      _updateState(() {
        _isLoading = false;
      });
      _updateState(() {});

      // Update home widget whenever prayer times are loaded
      try {
        HomeWidgetService.updateHomeScreenWidget()
            .then((_) {
              log('✅ Home widget updated after prayer times loaded');
            })
            .catchError((e) {
              log('⚠️ Failed to update home widget: $e');
            });

        // Also refresh the persistent prayer notification
        PrayerNotificationService()
            .refresh()
            .then((_) {
              log(
                '✅ Persistent prayer notification updated after prayer times loaded',
              );
            })
            .catchError((e) {
              log('⚠️ Failed to update persistent prayer notification: $e');
            });
      } catch (e) {
        log('⚠️ Failed to trigger home widget update: $e');
      }
    } catch (e) {
      if (!mounted) return;

      _updateState(() {
        _isLoading = false;
        // _error = e.toString(); // Commented out
      });
    }
  }

  Future<void> _editPrayerTime(PrayerListItem prayer) async {
    if (prayer.key == 'prayer_last_third') return;

    final timeParts = prayer.time.split(':');
    final initialTime = TimeOfDay(
      hour: int.tryParse(timeParts[0]) ?? 12,
      minute: int.tryParse(timeParts[1]) ?? 0,
    );

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).brightness == Brightness.dark
                ? const ColorScheme.dark(primary: Color(0xFF10B981))
                : const ColorScheme.light(primary: Color(0xFF059669)),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      final prefs = await SharedPreferences.getInstance();
      final formattedTime =
          '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';
      await prefs.setString('custom_time_${prayer.key}', formattedTime);
      await _loadPrayerTimes(); // Re-trigger load to refresh schedule and UI
    }
  }

  Future<void> _resetPrayerTime(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('custom_time_$key');
    await _loadPrayerTimes();
  }

  void _startNextPrayerTimer() {
    if (!mounted) return;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        _updateNextPrayer();
      } else {
        timer.cancel();
      }
    });
  }



  void _updateNextPrayer() async {
    if (!mounted || _prayerTimes == null) return;

    final now = DateTime.now();
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    NextPrayerInfo? nextPrayerInfo;

    for (final prayer in prayers) {
      // Skip Sunrise
      if (prayer.key == 'prayer_sunrise') continue;

      final timeParts = prayer.time.split(':');
      final prayerTime = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );

      if (prayerTime.isAfter(now)) {
        final difference = prayerTime.difference(now);
        final hours = difference.inHours;
        final minutes = difference.inMinutes % 60;
        final seconds = difference.inSeconds % 60;

        // Localize the numbers
        final hoursStr = isArabic
            ? toArabicDigits(hours.toString())
            : hours.toString();
        final minutesStr = isArabic
            ? toArabicDigits(minutes.toString())
            : minutes.toString();
        final secondsStr = isArabic
            ? toArabicDigits(seconds.toString())
            : seconds.toString();

        String remaining = '';
        if (hours > 0) remaining += '$hoursStr${'prayer_hours'.tr()} ';
        if (minutes > 0 || hours > 0) {
          remaining += '$minutesStr${'prayer_minutes'.tr()} ';
        }
        remaining += '$secondsStr${'prayer_seconds'.tr()}';

        nextPrayerInfo = NextPrayerInfo(
          name: prayer.name,
          time: prayer.time,
          remaining: remaining,
          key: prayer.key,
        );
        break;
      }
    }

    // If no prayer left today, show tomorrow's Fajr
    if (nextPrayerInfo == null) {
      final String fajrTime = prayers
          .firstWhere(
            (p) => p.key == 'prayer_fajr',
            orElse: () => prayers.first,
          )
          .time;
      final fajrParts = fajrTime.split(':');
      final tomorrowFajr = DateTime(
        now.year,
        now.month,
        now.day + 1,
        int.parse(fajrParts[0]),
        int.parse(fajrParts[1]),
      );

      final difference = tomorrowFajr.difference(now);
      final hours = difference.inHours;
      final minutes = difference.inMinutes % 60;
      final seconds = difference.inSeconds % 60;

      final hoursStr = isArabic
          ? toArabicDigits(hours.toString())
          : hours.toString();
      final minutesStr = isArabic
          ? toArabicDigits(minutes.toString())
          : minutes.toString();
      final secondsStr = isArabic
          ? toArabicDigits(seconds.toString())
          : seconds.toString();

      String remaining = '';
      if (hours > 0) remaining += '$hoursStr${'prayer_hours'.tr()} ';
      if (minutes > 0 || hours > 0) {
        remaining += '$minutesStr${'prayer_minutes'.tr()} ';
      }
      remaining += '$secondsStr${'prayer_seconds'.tr()}';

      nextPrayerInfo = NextPrayerInfo(
        name: 'prayer_fajr'.tr(),
        time: fajrTime,
        remaining: remaining,
        key: 'prayer_fajr',
      );
    }

    _countdown.value = nextPrayerInfo.remaining;
    // The date and the status of other prayers can change at minute boundaries.
    if (now.minute != _lastSavedMinute ||
        _nextPrayer?.key != nextPrayerInfo.key ||
        _nextPrayer?.name != nextPrayerInfo.name ||
        _nextPrayer?.time != nextPrayerInfo.time) {
      _updateState(() {
        _nextPrayer = nextPrayerInfo;
      });
    }

    // Save to SharedPreferences only if minute changed to avoid disk spam
    if (now.minute != _lastSavedMinute) {
      _lastSavedMinute = now.minute;
      final prefs = await SharedPreferences.getInstance();

      // For home screen, we might want to keep it simple without seconds or with 00 seconds
      // But keeping it consistent is fine if usage allows.
      // However, if home screen doesn't update every second, the seconds will be static "45s".
      // Better to save without seconds for Home Screen if it's static?
      // Or just save it.
      await prefs.setString(
        'next_prayer',
        '${nextPrayerInfo.name} ${'prayer_in'.tr()} ${nextPrayerInfo.remaining}',
      );
    }
  }



  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => _SearchLocationDialog(
        isDark: Theme.of(context).brightness == Brightness.dark,
        onPlaceSelected: (place) async {
          _updateState(() {
            _isLoading = true;
          });

          // Update user position
          final newPosition = Position(
            longitude: place.lon,
            latitude: place.lat,
            timestamp: DateTime.now(),
            accuracy: 0,
            altitude: 0,
            heading: 0,
            speed: 0,
            speedAccuracy: 0,
            altitudeAccuracy: 0,
            headingAccuracy: 0,
          );

          userPosition = newPosition;

          // Parse address components
          final parts = place.displayName.split(',');
          final city = parts.isNotEmpty
              ? parts.first.trim()
              : place.displayName;
          final country = parts.length > 1 ? parts.last.trim() : '';

          _userAddress = [city, country];

          // Load prayer times for new location
          await _loadPrayerTimes(position: newPosition);

          if (mounted) {
            _updateState(() {
              _isLoading = false;
            });
          }
        },
      ),
    );
  }

  Future<void> _backToCurrentLocation() async {
    // Prevent multiple taps while loading
    if (_isLoading) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_PrayerTimesScreenState._keyUseDefaultLocation, false);

      if (mounted) {
        _updateState(() {
          _useDefaultLocation = false;
          _isLoading = true;
        });
        _locationSpinController.repeat();
      } else {
        _useDefaultLocation = false;
      }

      // Step 1: Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Prompt user to enable GPS
        await Geolocator.openLocationSettings();
        // Wait a moment and re-check
        await Future.delayed(const Duration(seconds: 2));
        serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          // User did not enable, abort
          return;
        }
      }

      // Step 2: Check permission
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        // Open app settings so user can grant from there
        await Geolocator.openAppSettings();
        return;
      }

      if (permission == LocationPermission.denied) {
        // User declined permission again
        if (mounted) {
          _updateState(() => _hasLocationPermission = false);
        }
        return;
      }

      // Step 3: Permission granted — update state
      if (mounted) {
        _updateState(() => _hasLocationPermission = true);
      }

      // Step 4: Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 15));

      if (mounted) {
        _updateState(() => userPosition = position);
      }
      await locationService.saveCachedPosition(position);

      // Step 5: Refresh prayer times immediately
      await _loadPrayerTimes(position: position);
      _startNextPrayerTimer();

      // Step 6: Reverse-geocode address in background
      unawaited(() async {
        final resolved = await _loadAddressForPosition(position);
        if (!resolved) {
          await _loadAddress();
        }
      }());
    } catch (e) {
      log('Error switching to current location: $e');
    } finally {
      if (mounted) {
        _updateState(() {
          _isLoading = false;
        });
        _locationSpinController.stop();
        _locationSpinController.reset();
      }
    }
  }

  Future<bool> _loadAddressForPosition(Position position) async {
    try {
      final locale = context.locale;
      final isArabic = locale.languageCode == 'ar';
      await setLocaleIdentifier(locale.toString());
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      ).timeout(const Duration(seconds: 10));

      if (placemarks.isEmpty) return false;

      final place = placemarks.first;
      final separator = isArabic ? ' ، ' : ', ';

      final line1 = [
        place.locality,
        place.subAdministrativeArea,
      ].where((e) => e != null && e.trim().isNotEmpty).join(separator);

      final line2 = [
        place.administrativeArea,
        place.country,
      ].where((e) => e != null && e.trim().isNotEmpty).join(separator);

      if (mounted) {
        _updateState(() {
          _userAddress = [line1, line2];
        });
      } else {
        _userAddress = [line1, line2];
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cached_user_city', line1);
      await prefs.setString('cached_user_country', line2);
      if (_prayerTimes != null) {
        await prefs.setString('cached_user_timezone', _prayerTimes!.timezone);
      }

      return true;
    } catch (e) {
      log('Error loading address for position: $e');
      return false;
    }
  }

  Future<void> _setCurrentLocationAsDefault() async {
    if (userPosition == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();

      // Save current location as default
      await prefs.setDouble('default_latitude', userPosition!.latitude);
      await prefs.setDouble('default_longitude', userPosition!.longitude);
      await prefs.setBool(_PrayerTimesScreenState._keyUseDefaultLocation, true);

      // ALSO save to cached location that the widget reads
      await prefs.setDouble('cached_latitude', userPosition!.latitude);
      await prefs.setDouble('cached_longitude', userPosition!.longitude);

      if (mounted) {
        _updateState(() {
          _useDefaultLocation = true;
        });
      } else {
        _useDefaultLocation = true;
      }

      // Save address if available
      if (_userAddress != null && _userAddress!.isNotEmpty) {
        if (_userAddress!.isNotEmpty) {
          await prefs.setString('default_city', _userAddress![0] ?? '');
        }
        if (_userAddress!.length > 1) {
          await prefs.setString('default_country', _userAddress![1] ?? '');
        }
        // ALSO save to user_address that the widget reads
        await prefs.setStringList(
          'user_address',
          _userAddress!.map((e) => e ?? '').toList(),
        );
      }

      // Schedule prayer notifications for this location
      if (_prayerTimes != null) {
        final isArabic = context.locale.languageCode == 'ar';
        final notificationService = NotificationService();
        await notificationService.schedulePrayerNotifications(
          fajr: _prayerTimes!.timings.fajr,
          dhuhr: _prayerTimes!.timings.dhuhr,
          asr: _prayerTimes!.timings.asr,
          maghrib: _prayerTimes!.timings.maghrib,
          isha: _prayerTimes!.timings.isha,
          isArabic: isArabic,
        );
      }

      // Update home widget with new location
      try {
        await HomeWidgetService.updateHomeScreenWidget();
        log('✅ Home widget updated with new default location');
      } catch (e) {
        log('⚠️ Failed to update home widget: $e');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'common_location_saved'.tr(),
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      log('Error saving default location: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'common_error'.tr(),
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }



  PrayerStatus _getPrayerStatus(String prayerName, String prayerTime) {
    if (_nextPrayer?.name == prayerName) {
      return PrayerStatus.next;
    }

    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;
    final timeParts = prayerTime.split(':');
    final prayerMinutes =
        int.parse(timeParts[0]) * 60 + int.parse(timeParts[1]);

    // Special handling for last third of night:
    // Night spans from Isha → Fajr (next day), so we must NOT mark it
    // as "passed" simply because midnight has passed.
    // Find the prayer that triggered this call
    final matchingPrayer = prayers.where((p) => p.name == prayerName);
    if (matchingPrayer.isNotEmpty && matchingPrayer.first.key == 'prayer_last_third') {
      return _getLastThirdStatus();
    }

    if (prayerMinutes < currentMinutes) {
      return PrayerStatus.passed;
    }

    return PrayerStatus.upcoming;
  }

  /// Determine the status of the last third of the night.
  /// Night = Isha → Fajr(next day). Last third = Isha + 2/3 * nightDuration.
  /// We must NOT rely on midnight as a day boundary.
  PrayerStatus _getLastThirdStatus() {
    try {
      final now = DateTime.now();

      // Get Isha and Fajr times
      final ishaPrayer = prayers.firstWhere((p) => p.key == 'prayer_isha');
      final fajrPrayer = prayers.firstWhere((p) => p.key == 'prayer_fajr');
      final lastThirdPrayer = prayers.firstWhere((p) => p.key == 'prayer_last_third');

      final ishaParts = ishaPrayer.time.split(':');
      final fajrParts = fajrPrayer.time.split(':');
      final lastThirdParts = lastThirdPrayer.time.split(':');

      final ishaMinutes = int.parse(ishaParts[0]) * 60 + int.parse(ishaParts[1]);
      final fajrMinutes = int.parse(fajrParts[0]) * 60 + int.parse(fajrParts[1]);
      final lastThirdMinutes = int.parse(lastThirdParts[0]) * 60 + int.parse(lastThirdParts[1]);
      final currentMinutes = now.hour * 60 + now.minute;

      // Normalize everything relative to Isha as "start of night".
      // Fajr is always < Isha in clock terms (e.g., Isha 20:00, Fajr 05:00).
      // Add 24h (1440 min) to values that wrapped past midnight.
      int normalizeFajr = fajrMinutes < ishaMinutes
          ? fajrMinutes + 1440
          : fajrMinutes;
      int normalizeLastThird = lastThirdMinutes < ishaMinutes
          ? lastThirdMinutes + 1440
          : lastThirdMinutes;
      int normalizeCurrent = currentMinutes < ishaMinutes
          ? currentMinutes + 1440
          : currentMinutes;

      // Before Isha in real clock AND also before Fajr?
      // This means daytime — after Fajr but before Isha.
      if (currentMinutes >= fajrMinutes && currentMinutes < ishaMinutes) {
        // Daytime: last third has passed (it ended at Fajr)
        return PrayerStatus.passed;
      }

      // Now we are in the night period (after Isha or before Fajr).
      if (normalizeCurrent >= ishaMinutes && normalizeCurrent < normalizeLastThird) {
        // Between Isha and last third start → upcoming
        return PrayerStatus.upcoming;
      }

      if (normalizeCurrent >= normalizeLastThird && normalizeCurrent < normalizeFajr) {
        // Inside last third → next/active
        return PrayerStatus.next;
      }

      // After Fajr (normalized) → passed
      return PrayerStatus.passed;
    } catch (e) {
      // Fallback to default behavior
      return PrayerStatus.upcoming;
    }
  }

  String _formatTime12Hour(String time24, {bool localize = false}) {
    final parts = time24.split(':');
    final hour = int.parse(parts[0]);
    final minute = parts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

    if (localize) {
      final locale = Localizations.localeOf(context);
      if (locale.languageCode == 'ar') {
        final localizedHour = toArabicDigits(hour12.toString());
        final localizedMinute = toArabicDigits(minute);
        final localizedPeriod = period == 'AM' ? 'ص' : 'م';
        return '$localizedHour:$localizedMinute $localizedPeriod';
      }
    }
    return '$hour12:$minute $period';
  }

  // Commented out unused method - keeping for future use
  // Widget _buildMosqueFinderButton(bool isDark, Responsive responsive) {
  //   final isLandscape = responsive.isLandscape;
  //   final isArabic = context.locale.languageCode == 'ar';
  //   return Container(
  //     margin: EdgeInsets.zero,
  //     decoration: BoxDecoration(
  //       color: isDark ? const Color(0xFF1E293B) : Colors.white,
  //       borderRadius: BorderRadius.circular(
  //         responsive.radius(isLandscape ? 12 : 16),
  //       ),
  //       border: Border.all(
  //         color: isDark ? Colors.white10 : Colors.grey.withValues(alpha: 0.1),
  //       ),
  //     ),
  //     child: Material(
  //       color: Colors.transparent,
  //       child: InkWell(
  //         borderRadius: BorderRadius.circular(
  //           responsive.radius(isLandscape ? 12 : 16),
  //         ),
  //         onTap: () {
  //           Navigator.push(
  //             context,
  //             MaterialPageRoute(
  //               builder: (context) => const NearestMosqueScreen(),
  //             ),
  //           );
  //         },
  //         child: Padding(
  //           padding: EdgeInsets.all(isLandscape ? 12 : responsive.sp(16)),
  //           child: Row(
  //             children: [
  //               Container(
  //                 padding: EdgeInsets.all(isLandscape ? 8 : responsive.sp(10)),
  //                 decoration: BoxDecoration(
  //                   color: const Color(0xFF10B981).withValues(alpha: 0.1),
  //                   shape: BoxShape.circle,
  //                 ),
  //                 child: Icon(
  //                   FlutterIslamicIcons.mosque,
  //                   color: const Color(0xFF10B981),
  //                   size: isLandscape ? 20 : responsive.iconSize(24),
  //                 ),
  //             ),
  //             SizedBox(width: isLandscape ? 12 : responsive.sp(16)),
  //             Expanded(
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text(
  //                     'mosque_finder_title'.tr(),
  //                     style: TextStyle(
  //                       fontSize: isLandscape ? 14 : responsive.fontSize(16),
  //                       fontWeight: FontWeight.bold,
  //                       color: isDark ? Colors.white : Colors.black87,
  //                       fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
  //                     ),
  //                   ),
  //                   if (!isLandscape) SizedBox(height: responsive.sp(4)),
  //                   if (!isLandscape)
  //                     Text(
  //                       'find_nearest_mosque'.tr(),
  //                       style: TextStyle(
  //                         fontSize: responsive.fontSize(12),
  //                         color: isDark ? Colors.white60 : Colors.black54,
  //                         fontFamily: isArabic
  //                             ? 'IBM Plex Sans Arabic'
  //                             : null,
  //                       ),
  //                     ),
  //                 ],
  //               ),
  //             ),
  //             Icon(
  //               FlutterIslamicIcons.crescentMoon,
  //               color: isDark ? Colors.white30 : Colors.black26,
  //               size: isLandscape ? 14 : responsive.iconSize(16),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  /// Calculate the start time of the last third of the night.
  /// Night = Isha → Fajr (next day). Last third starts at Isha + 2/3 * nightDuration.
  String _calculateLastThird(String ishaTime, String fajrTime) {
    try {
      final now = DateTime.now();

      final ishaParts = ishaTime.split(':');
      final isha = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(ishaParts[0]),
        int.parse(ishaParts[1]),
      );

      final fajrParts = fajrTime.split(':');
      var fajr = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(fajrParts[0]),
        int.parse(fajrParts[1]),
      );

      // Fajr is always the next day relative to Isha
      // e.g. Isha 20:00, Fajr 05:00 — Fajr must be tomorrow
      if (fajr.isBefore(isha) || fajr.isAtSameMomentAs(isha)) {
        fajr = fajr.add(const Duration(days: 1));
      }

      final nightDuration = fajr.difference(isha);
      final twoThirds = Duration(seconds: (nightDuration.inSeconds * 2) ~/ 3);

      final lastThirdStart = isha.add(twoThirds);

      final hour = lastThirdStart.hour.toString().padLeft(2, '0');
      final minute = lastThirdStart.minute.toString().padLeft(2, '0');

      return "$hour:$minute";
    } catch (e) {
      return "00:00";
    }
  }
}
