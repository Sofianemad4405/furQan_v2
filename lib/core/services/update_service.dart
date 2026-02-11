import 'dart:developer';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:upgrader/upgrader.dart';

class UpdateService {
  UpdateService();

  /// Checks for updates and initiates the flexible update flow (Android)
  /// or shows an update dialog (iOS) if available.
  /// Safe to call on app startup.
  Future<void> checkForUpdate(BuildContext context) async {
    if (Platform.isAndroid) {
      await _checkAndroidUpdate();
    } else if (Platform.isIOS) {
      await _checkIOSUpdate(context);
    }
  }

  Future<void> _checkAndroidUpdate() async {
    try {
      log('UpdateService: Checking for Android updates...');
      final AppUpdateInfo info = await InAppUpdate.checkForUpdate();

      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        log(
          'UpdateService: Update available (${info.availableVersionCode}). Starting flexible update...',
        );
        await InAppUpdate.startFlexibleUpdate();
        log('UpdateService: Download finished. Completing update...');
        await InAppUpdate.completeFlexibleUpdate();
        log('UpdateService: Update completed.');
      } else {
        log('UpdateService: No Android update available.');
      }
    } catch (e) {
      log('UpdateService: Android update check failed: $e');
    }
  }

  Future<void> _checkIOSUpdate(BuildContext context) async {
    try {
      log('UpdateService: Checking for iOS updates...');

      // Initialize Upgrader
      final upgrader = Upgrader(
        debugLogging: true,
        durationUntilAlertAgain:
            Duration.zero, // Always alert if checked explicitly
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

        if (context.mounted) {
          // Show iOS style dialog manually to ensure control
          showCupertinoDialog(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return CupertinoAlertDialog(
                title: const Text('Update Available'),
                content: Text(
                  'A new version of the app is available.\n\nCurrent Version: $currentVersion\nStore Version: $storeVersion\n\nPlease update to continue using the latest features.',
                ),
                actions: <Widget>[
                  CupertinoDialogAction(
                    child: const Text('Later'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  CupertinoDialogAction(
                    isDefaultAction: true,
                    child: const Text('Update'),
                    onPressed: () {
                      // Open App Store using upgrader's method which handles the URL
                      upgrader.sendUserToAppStore();
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              );
            },
          );
        }
      } else {
        log('UpdateService: No iOS update available.');
      }
    } catch (e) {
      log('UpdateService: iOS update check failed: $e');
    }
  }
}
