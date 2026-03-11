import 'dart:developer';
import 'package:awesome_notifications/awesome_notifications.dart';

/// Manages the persistent download-progress notification shown while
/// bulk-downloading surah audio files.
class DownloadNotificationService {
  static final DownloadNotificationService instance =
      DownloadNotificationService._();
  DownloadNotificationService._();

  static const int _notificationId = 9001;
  static const String channelKey = 'download_progress';

  int _lastBulkPercent = -1;
  int _lastSinglePercent = -1;

  void resetBulkThrottle() => _lastBulkPercent = -1;
  void resetSingleThrottle() => _lastSinglePercent = -1;

  /// Shows or updates the ongoing progress notification.
  Future<void> showProgress({
    required String reciterName,
    required int current,
    required int total,
    required double currentSurahProgress, // 0.0 to 1.0
    required bool isArabic,
  }) async {
    if (total <= 0) return;
    
    final overallProgress = ((current - 1).clamp(0, total) + currentSurahProgress) / total;
    final percent = (overallProgress * 100).round().clamp(0, 100);

    // Throttle updates
    if (percent == _lastBulkPercent && percent != 100 && percent != 0) return;
    _lastBulkPercent = percent;
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _notificationId,
          channelKey: channelKey,
          title: isArabic ? 'جاري تحميل $reciterName' : 'Downloading $reciterName',
          body: isArabic
              ? 'السورة $current من $total'
              : 'Surah $current of $total',
          notificationLayout: NotificationLayout.ProgressBar,
          progress: percent.toDouble(),
          locked: true,
          autoDismissible: false,
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'cancel_download',
            label: isArabic ? 'إلغاء' : 'Cancel',
            autoDismissible: true,
          ),
        ],
      );
    } catch (e) {
      log('⚠️ DownloadNotificationService.showProgress error: $e');
    }
  }

  /// Replaces the progress notification with a short completion notice.
  Future<void> showComplete({
    required String reciterName,
    required int count,
    required bool isArabic,
  }) async {
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _notificationId,
          channelKey: channelKey,
          title: isArabic ? 'اكتمل التحميل ✓' : 'Download complete ✓',
          body: isArabic
              ? 'تم تحميل $count سورة من $reciterName'
              : '$count surahs from $reciterName downloaded',
          notificationLayout: NotificationLayout.Default,
          autoDismissible: true,
        ),
      );
    } catch (e) {
      log('⚠️ DownloadNotificationService.showComplete error: $e');
    }
  }

  /// Cancels the progress notification immediately.
  Future<void> dismiss() async {
    try {
      resetBulkThrottle();
      await AwesomeNotifications().cancel(_notificationId);
    } catch (e) {
      log('⚠️ DownloadNotificationService.dismiss error: $e');
    }
  }

  /// Shows or updates the ongoing progress notification for a single surah.
  Future<void> showSingleProgress({
    required String surahName,
    required String reciterName,
    required double progress, // 0.0 to 1.0
    required bool isArabic,
  }) async {
    final percent = (progress * 100).round().clamp(0, 100);

    // Throttle updates
    if (percent == _lastSinglePercent && percent != 100 && percent != 0) return;
    _lastSinglePercent = percent;
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _notificationId + 1,
          channelKey: channelKey,
          title: isArabic ? 'جاري تحميل سورة $surahName' : 'Downloading Surah $surahName',
          body: reciterName,
          notificationLayout: NotificationLayout.ProgressBar,
          progress: percent.toDouble(),
          locked: true,
          autoDismissible: false,
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'cancel_single_download',
            label: isArabic ? 'إلغاء' : 'Cancel',
            autoDismissible: true,
          ),
        ],
      );
    } catch (e) {
      log('⚠️ DownloadNotificationService.showSingleProgress error: $e');
    }
  }

  /// Replaces the progress notification with a short completion notice for a single surah.
  Future<void> showSingleComplete({
    required String surahName,
    required String reciterName,
    required bool isArabic,
  }) async {
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _notificationId + 1,
          channelKey: channelKey,
          title: isArabic ? 'اكتمل التحميل ✓' : 'Download complete ✓',
          body: isArabic
              ? 'تم تحميل سورة $surahName بصوت $reciterName'
              : 'Surah $surahName by $reciterName downloaded',
          notificationLayout: NotificationLayout.Default,
          autoDismissible: true,
        ),
      );
    } catch (e) {
      log('⚠️ DownloadNotificationService.showSingleComplete error: $e');
    }
  }

  /// Cancels the single surah progress notification immediately.
  Future<void> dismissSingle() async {
    try {
      resetSingleThrottle();
      await AwesomeNotifications().cancel(_notificationId + 1);
    } catch (e) {
      log('⚠️ DownloadNotificationService.dismissSingle error: $e');
    }
  }
}

