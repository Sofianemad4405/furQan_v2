import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/features/settings/presentation/widgets/glass_card.dart';
import 'package:furqan/features/settings/presentation/widgets/section_header.dart';
import 'package:furqan/features/settings/presentation/widgets/toggle_settings.dart';
import 'package:iconsax/iconsax.dart';

class NotificationsSection extends StatefulWidget {
  const NotificationsSection({
    super.key,
    required this.isDark,
    required this.notificationsPrayer,
    required this.notificationsReading,
    required this.notificationsChallenges,
    required this.onNotificationsPrayerChanged,
    required this.onNotificationsReadingChanged,
    required this.onNotificationsChallengesChanged,
  });
  final bool isDark;
  final bool notificationsPrayer;
  final bool notificationsReading;
  final bool notificationsChallenges;
  final ValueChanged<bool> onNotificationsPrayerChanged;
  final ValueChanged<bool> onNotificationsReadingChanged;
  final ValueChanged<bool> onNotificationsChallengesChanged;

  @override
  State<NotificationsSection> createState() => _NotificationsSectionState();
}

class _NotificationsSectionState extends State<NotificationsSection> {
  bool _isSendingTest = false;

  Future<void> _sendTestNotification() async {
    setState(() => _isSendingTest = true);

    try {
      final notificationService = NotificationService();
      await notificationService.initialize();
      await notificationService.showTestNotification(
        title: context.locale.languageCode == 'ar'
            ? '🔔 إشعار تجريبي'
            : '🔔 Test Notification',
        body: context.locale.languageCode == 'ar'
            ? 'الإشعارات تعمل بنجاح! سوف تتلقى تذكيرات في الساعة 9 صباحاً و6 مساءً و9 مساءً'
            : 'Notifications are working! You will receive reminders at 9am, 6pm, and 9pm',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.locale.languageCode == 'ar'
                  ? 'تم إرسال الإشعار التجريبي!'
                  : 'Test notification sent!',
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSendingTest = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      isDark: widget.isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            isDark: widget.isDark,
            icon: Iconsax.notification5,
            title: 'settings_notifications_title'.tr(),
          ),
          const SizedBox(height: 16),
          ToggleSettings(
            isDark: widget.isDark,
            label: 'settings_notifications_prayer_reminders'.tr(),
            value: widget.notificationsPrayer,
            onChanged: widget.onNotificationsPrayerChanged,
          ),
          const Divider(height: 24),
          ToggleSettings(
            isDark: widget.isDark,
            label: 'settings_notifications_reading_reminders'.tr(),
            value: widget.notificationsReading,
            onChanged: widget.onNotificationsReadingChanged,
          ),
          const Divider(height: 24),
          ToggleSettings(
            isDark: widget.isDark,
            label: 'settings_notifications_challenge_updates'.tr(),
            value: widget.notificationsChallenges,
            onChanged: widget.onNotificationsChallengesChanged,
          ),
          const Divider(height: 24),
          // Test notification button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSendingTest ? null : _sendTestNotification,
              icon: _isSendingTest
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Iconsax.notification_bing, size: 18),
              label: Text(
                context.locale.languageCode == 'ar'
                    ? 'إرسال إشعار تجريبي'
                    : 'Send Test Notification',
                style: TextStyle(
                  fontFamily: context.locale.languageCode == 'ar'
                      ? 'IBM Plex Sans Arabic'
                      : null,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
