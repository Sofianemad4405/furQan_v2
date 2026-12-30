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
      }
    }
  }

  Future<void> _initLocationService() async {
    final prefs = await SharedPreferences.getInstance();
    locationService = LocationService(prefs);
    _useDefaultLocation =
        prefs.getBool(_PrayerTimesScreenState._keyUseDefaultLocation) ?? false;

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
      await prefs.setBool(
        _PrayerTimesScreenState._keyUseDefaultLocation,
        false,
      );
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
      if (mounted &&
          !_manuallySelected &&
          address != null &&
          address.length >= 2) {
        // Save to cache for next time
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_user_city', address[1] ?? '');
        if (address.length > 2) {
          await prefs.setString('cached_user_country', address[2] ?? '');
        }
        if (address.isNotEmpty) {
          await prefs.setString('cached_user_timezone', address[0] ?? '');
        }

        if (!_manuallySelected) {
          _updateState(() => _userAddress = address);
        }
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
      await prefs.setBool(
        _PrayerTimesScreenState._keyUseDefaultLocation,
        false,
      );
    }

    try {
      // Check if location permission is already granted
      final permissionGranted = await locationService
          .isLocationPermissionGranted();

      // If permission not granted, check if we should show the dialog
      if (!permissionGranted && mounted) {
        // Check if we've already asked before (don't spam user)
        final hasAsked = await LocationPermissionHandler.hasAskedPermission();

        if (!mounted) return null;
        if (!hasAsked) {
          // First time - show the explanation dialog and get position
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
          .getPrayerResponseEntity(
            effectivePosition,
            countryCode: _selectedCountryCode,
          );

      if (!mounted) return;

      if (response == null) {
        _updateState(() => _isLoading = false);
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      if (!mounted || effectivePosition != userPosition) return;
      _prayerTimes = response;
      _repository = UnifiedPrayerTimesRepository(prefs);
      prayers = prayerRows(response.timings, prefs, DateTime.now());
      final isArabic = context.locale.languageCode == 'ar';
      _timer.update(context, enabled: prayers.isNotEmpty);
      _updateNextPrayer();
      _updateState(() => _isLoading = false);

      // A city preview must not replace alerts for the pinned location.
      if (_manuallySelected) return;
      await _refreshPrayerServices(response, isArabic);
    } catch (error) {
      log('Could not load prayer times', error: error);
      _updateState(() => _isLoading = false);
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
                ? const ColorScheme.dark(primary: FurqanColors.emeraldBright)
                : const ColorScheme.light(primary: FurqanColors.emerald),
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

  void _updateNextPrayer() {
    if (!mounted || _prayerTimes == null) return;

    final now = DateTime.now();
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    final status = _repository.determinePrayerStatus(
      _prayerTimes!.timings,
      now,
    );
    _countdown.value = formatPrayerCountdown(
      status.remaining,
      isArabic: isArabic,
    );
    final next = prayers
        .where((p) => p.key == status.prayerNameKey)
        .firstOrNull;
    if (now.minute != _lastDisplayedMinute ||
        _nextPrayer != next ||
        _nextTarget != status.targetTime) {
      _updateState(() {
        _nextPrayer = next;
        _nextTarget = status.targetTime;
      });
    }
    _lastDisplayedMinute = now.minute;
  }

  void _showSearchDialog() {
    showDialog<PlaceResult>(
      context: context,
      builder: (context) => SearchLocationDialog(
        search: context.read<PlaceSearchService>(),
        isDark: Theme.of(context).brightness == Brightness.dark,
      ),
    ).then((place) {
      if (!mounted || place == null) return;
      final parts = place.displayName.split(',').map((s) => s.trim()).toList();
      final position = Position(
        longitude: place.lon,
        latitude: place.lat,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );
      // A search selects a city for this visit. Only the pin action persists it.
      _updateState(() {
        _manuallySelected = true;
        _selectedCountryCode = place.countryCode;
        userPosition = position;
        _userAddress = [parts.first, parts.length > 1 ? parts.last : ''];
      });
      _loadPrayerTimes(position: position);
    });
  }

  Future<void> _backToCurrentLocation() async {
    // Prevent multiple taps while loading
    if (_isLoading) return;

    try {
      _updateState(() => _isLoading = true);
      _locationSpinController.repeat();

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
        if (mounted && !_useDefaultLocation) {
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
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      ).timeout(const Duration(seconds: 15));

      if (!mounted) return;
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      // Keep the pin until GPS succeeds. Never publish the old city with new times.
      await locationService.saveCachedPosition(position);
      await prefs.remove('user_address');
      await prefs.remove('cached_user_city');
      await prefs.remove('cached_user_country');
      await prefs.setBool(_PrayerTimesScreenState._keyUseDefaultLocation, false);
      if (!mounted) return;
      _updateState(() {
        _useDefaultLocation = false;
        _manuallySelected = false;
        _selectedCountryCode = null;
        _userAddress = null;
        userPosition = position;
      });
      await _loadAddressForPosition(position);
      if (mounted && userPosition == position && !_useDefaultLocation) {
        await _loadPrayerTimes(position: position);
      }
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

  Future<void> _loadAddressForPosition(Position position) async {
    try {
      final locale = context.locale;
      final isArabic = locale.languageCode == 'ar';
      await setLocaleIdentifier(locale.toString());
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      ).timeout(const Duration(seconds: 10));

      if (placemarks.isEmpty) return;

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

      final prefs = await SharedPreferences.getInstance();
      if (!mounted || userPosition != position || _useDefaultLocation) return;
      _updateState(() {
        _userAddress = [line1, line2];
        _selectedCountryCode = place.isoCountryCode;
      });
      await prefs.setStringList('user_address', [line1, line2]);
      await prefs.setString('cached_user_city', line1);
      await prefs.setString('cached_user_country', line2);
    } catch (e) {
      log('Error loading address for position: $e');
    }
  }

  Future<void> _setCurrentLocationAsDefault() async {
    if (userPosition == null || _isLoading || _prayerTimes == null) return;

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
          _manuallySelected = false;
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

      if (_prayerTimes != null && mounted) {
        await _refreshPrayerServices(
          _prayerTimes!,
          context.locale.languageCode == 'ar',
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'common_location_saved'.tr(),
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: FurqanColors.emeraldInk,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(FurqanRadius.md),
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
              borderRadius: BorderRadius.circular(FurqanRadius.md),
            ),
          ),
        );
      }
    }
  }

  Future<void> _refreshPrayerServices(
    PrayerResponseEntity response,
    bool isArabic,
  ) async {
    final banner = context.read<PrayerNotificationService>();
    try {
      await _repository.saveScheduleCountry(response);
      if (!mounted || _prayerTimes != response) return;
      await context.read<NotificationService>().scheduleMultiDayPrayerNotifications(
        today: response.timings.schedule,
        isArabic: isArabic,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: FurqanColors.nightRaised,
            content: Text(
              'prayer_alert_update_failed'.tr(),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        );
      }
    }
    // A rejected alarm must not block the widget or banner.
    try {
      await Future.wait([
        HomeWidgetService.updateHomeScreenWidget(),
        banner.refresh(),
      ]);
    } catch (error) {
      log('Could not refresh prayer widget or banner', error: error);
    }
  }
}
