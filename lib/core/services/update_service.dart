import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:upgrader/upgrader.dart';
import 'package:version/version.dart';

class UpdateService {
  static bool _hasShownDialog = false;

  /// Checks for updates and handles the update flow for both Android and iOS.
  /// [minSupportedVersion] is optional and can be fetched from a remote config or API.
  /// If [minSupportedVersion] > current version, a critical/force update is enforced.
  Future<void> checkForUpdate(
    BuildContext context, {
    String? minSupportedVersion,
  }) async {
    // 1. Ensure it only runs on release builds (not debug)
    if (kDebugMode) {
      log('UpdateService: Skipping update check in debug mode.');
      return;
    }

    try {
      bool isCritical = false;

      // 2. Determine if the update is critical
      if (minSupportedVersion != null && minSupportedVersion.isNotEmpty) {
        try {
          final PackageInfo packageInfo = await PackageInfo.fromPlatform();
          final String currentVersionStr = packageInfo.version;

          final Version currentVer = Version.parse(currentVersionStr);
          final Version minVer = Version.parse(minSupportedVersion);

          if (currentVer < minVer) {
            isCritical = true;
          }
        } catch (e) {
          log('UpdateService: Version parsing error: $e');
        }
      }

      // 3. Delegate to platform-specific logic
      if (Platform.isAndroid) {
        await _checkAndroidUpdate(isCritical: isCritical);
      } else if (Platform.isIOS) {
        if (context.mounted) {
          await _checkIOSUpdate(context, isCritical: isCritical);
        }
      }
    } catch (e) {
      log('UpdateService: Failed to check for update: $e');
    }
  }

  Future<void> _checkAndroidUpdate({required bool isCritical}) async {
    try {
      log(
        'UpdateService: Checking for Android updates (isCritical: $isCritical)...',
      );
      final AppUpdateInfo info = await InAppUpdate.checkForUpdate();

      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        // You can also consider the Play Store priority here (e.g. info.updatePriority >= 4)
        if (isCritical || info.updatePriority >= 4) {
          log(
            'UpdateService: Critical update required. Starting immediate update...',
          );
          await InAppUpdate.performImmediateUpdate();
        } else {
          log(
            'UpdateService: Optional update available. Starting flexible update...',
          );
          final AppUpdateResult result =
              await InAppUpdate.startFlexibleUpdate();

          if (result == AppUpdateResult.success) {
            log('UpdateService: Flexible update downloaded. Completing...');
            await InAppUpdate.completeFlexibleUpdate();
          }
        }
      } else {
        log('UpdateService: No Android update available.');
      }
    } catch (e) {
      log('UpdateService: Android update check failed safely: $e');
    }
  }

  Future<void> _checkIOSUpdate(
    BuildContext context, {
    required bool isCritical,
  }) async {
    // Show update dialog only once per session unless it's critical
    if (_hasShownDialog && !isCritical) {
      log(
        'UpdateService: iOS optional update dialog already shown this session.',
      );
      return;
    }

    try {
      log(
        'UpdateService: Checking for iOS updates (isCritical: $isCritical)...',
      );

      // Initialize Upgrader manually to retrieve version info without using UpgradeAlert widget
      final upgrader = Upgrader(
        debugLogging: false,
        durationUntilAlertAgain: isCritical
            ? Duration.zero
            : const Duration(hours: 24),
      );

      await upgrader.initialize();

      if (upgrader.isUpdateAvailable()) {
        final String storeVersion =
            upgrader.currentAppStoreVersion ?? 'Unknown';
        final String currentVersion =
            upgrader.currentInstalledVersion ?? 'Unknown';

        log(
          'UpdateService: iOS Update available. Store: $storeVersion, Current: $currentVersion',
        );

        if (!context.mounted) return;
        _hasShownDialog = true;

        showCupertinoDialog(
          context: context,
          barrierDismissible: !isCritical,
          builder: (BuildContext dialogContext) {
            return PopScope(
              canPop: !isCritical, // Prevent back button dismissal if critical
              child: CupertinoAlertDialog(
                title: Text(
                  isCritical ? 'Update Required' : 'Update Available',
                ),
                content: Text(
                  isCritical
                      ? 'A critical update is required to continue using the app.\n\nPlease update to the latest version ($storeVersion).'
                      : 'A new version of the app is available.\n\nCurrent: $currentVersion\nNew: $storeVersion\n\nWould you like to update now?',
                ),
                actions: <Widget>[
                  if (!isCritical)
                    CupertinoDialogAction(
                      child: const Text('Later'),
                      onPressed: () => Navigator.of(dialogContext).pop(),
                    ),
                  CupertinoDialogAction(
                    isDefaultAction: true,
                    child: const Text('Update'),
                    onPressed: () {
                      // Redirect to the App Store
                      upgrader.sendUserToAppStore();
                      if (!isCritical) {
                        Navigator.of(dialogContext).pop();
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      } else {
        log('UpdateService: No iOS update available.');
      }
    } catch (e) {
      log('UpdateService: iOS update check failed safely: $e');
    }
  }
}
