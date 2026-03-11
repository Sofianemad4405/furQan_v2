package com.sofiiiaaan.furqan

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File

/**
 * Native Android home-screen widget for prayer times.
 *
 * Architecture:
 * 1. Flutter renders a static PNG background image (via home_widget package).
 * 2. This provider loads that image and overlays a native [Chronometer] for
 * ```
 *     the live countdown so it ticks smoothly without Flutter involvement.
 * ```
 * Countdown-never-negative strategy:
 * - The Chronometer is configured with `countDown = true`.
 * - An exact alarm fires at `targetTimestamp` to immediately hide
 * ```
 *    the Chronometer and request Flutter to recalculate the next prayer.
 * ```
 * - A safety alarm fires 1 second *before* the target to proactively
 * ```
 *    hide the Chronometer (covers cases where the exact alarm is delayed
 *    by Doze or battery optimisation).
 * ```
 * - Every call to [renderWidget] re-checks `remaining` and hides the
 * ```
 *    Chronometer if it's ≤ 0 — even if alarms were missed or delayed.
 * ```
 */
class PrayerTimesWidgetProvider : HomeWidgetProvider() {

    companion object {
        private const val TAG = "PrayerTimesWidget"
        // Alarm request codes — must not collide with each other
        private const val ALARM_RC_AT_PRAYER = 9876
        private const val ALARM_RC_SAFETY = 9877
        // Extra to distinguish alarm types
        private const val EXTRA_ALARM_TYPE = "alarm_type"
        private const val ALARM_TYPE_PRAYER = "prayer_reached"
        private const val ALARM_TYPE_SAFETY = "safety_hide"
    }

    // ─── lifecycle callbacks ─────────────────────────────────

    override fun onUpdate(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetIds: IntArray,
            widgetData: SharedPreferences,
    ) {
        Log.d(TAG, "onUpdate called for ${appWidgetIds.size} widget(s)")
        // Render immediately (no delay) — the image is pre-rendered by Flutter
        // before it triggers the native update.
        refreshAllWidgets(context, appWidgetManager, appWidgetIds, widgetData)
    }

    override fun onEnabled(context: Context) {
        super.onEnabled(context)
        Log.d(TAG, "First widget placed — requesting Flutter render")
        triggerFlutterUpdate(context)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        cancelAllAlarms(context)
        Log.d(TAG, "Last widget removed — alarms cancelled")
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)

        // Handle our own alarm-triggered intents
        val alarmType = intent.getStringExtra(EXTRA_ALARM_TYPE) ?: return
        Log.d(TAG, "Alarm received: $alarmType")

        val appWidgetManager = AppWidgetManager.getInstance(context)
        val ids =
                appWidgetManager.getAppWidgetIds(
                        ComponentName(context, PrayerTimesWidgetProvider::class.java)
                )
        if (ids.isEmpty()) return

        val widgetData = es.antonborri.home_widget.HomeWidgetPlugin.getData(context)

        when (alarmType) {
            ALARM_TYPE_SAFETY -> {
                // Pre-emptive hide: render with Chronometer hidden
                renderWidgets(context, appWidgetManager, ids, widgetData)
            }
            ALARM_TYPE_PRAYER -> {
                // Prayer time reached — hide chrono, trigger Flutter to compute next prayer
                renderWidgets(context, appWidgetManager, ids, widgetData)
                triggerFlutterUpdate(context)
                // Re-render after Flutter had time to write new SharedPrefs
                Handler(Looper.getMainLooper())
                        .postDelayed(
                                {
                                    val freshData =
                                            es.antonborri.home_widget.HomeWidgetPlugin.getData(
                                                    context
                                            )
                                    val freshIds =
                                            appWidgetManager.getAppWidgetIds(
                                                    ComponentName(
                                                            context,
                                                            PrayerTimesWidgetProvider::class.java
                                                    )
                                            )
                                    if (freshIds.isNotEmpty()) {
                                        refreshAllWidgets(
                                                context,
                                                appWidgetManager,
                                                freshIds,
                                                freshData
                                        )
                                    }
                                },
                                3000
                        )
            }
        }
    }

    // ─── core logic ──────────────────────────────────────────

    /** Full refresh: render widgets + schedule alarms for the next prayer. */
    private fun refreshAllWidgets(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetIds: IntArray,
            widgetData: SharedPreferences,
    ) {
        val targetTs = widgetData.getLong("next_prayer_timestamp", 0L)
        val now = System.currentTimeMillis()

        if (targetTs > 0L && now >= targetTs) {
            // Data is stale — hide chronometer immediately, ask Flutter to refresh
            Log.w(TAG, "Prayer time already passed (now=$now >= target=$targetTs)")
            renderWidgets(context, appWidgetManager, appWidgetIds, widgetData)
            triggerFlutterUpdate(context)
            Handler(Looper.getMainLooper())
                    .postDelayed(
                            {
                                val freshData =
                                        es.antonborri.home_widget.HomeWidgetPlugin.getData(context)
                                val freshIds =
                                        appWidgetManager.getAppWidgetIds(
                                                ComponentName(
                                                        context,
                                                        PrayerTimesWidgetProvider::class.java
                                                )
                                        )
                                if (freshIds.isNotEmpty()) {
                                    refreshAllWidgets(
                                            context,
                                            appWidgetManager,
                                            freshIds,
                                            freshData
                                    )
                                }
                            },
                            3000
                    )
            return
        }

        renderWidgets(context, appWidgetManager, appWidgetIds, widgetData)
        scheduleAlarms(context, targetTs)
    }

    /** Build RemoteViews for every widget ID and push to the launcher. */
    private fun renderWidgets(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetIds: IntArray,
            widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.prayer_times_widget)

            // ── background image ──
            val imagePath = widgetData.getString("prayer_widget_image", null)
            if (imagePath != null) {
                val file = File(imagePath)
                if (file.exists()) {
                    try {
                        val bitmap: Bitmap = BitmapFactory.decodeFile(file.absolutePath)
                        views.setImageViewBitmap(R.id.prayer_widget_image, bitmap)
                    } catch (e: Exception) {
                        Log.e(TAG, "Failed to decode widget image: $e")
                    }
                }
            }

            // ── countdown chronometer ──
            val targetTs = widgetData.getLong("next_prayer_timestamp", 0L)
            val now = System.currentTimeMillis()
            val remaining = targetTs - now

            // Only show the Chronometer if we have > 2 s of remaining time.
            // The 2-second buffer avoids a brief flash of "00:00:0-1" when the
            // alarm fires a tiny bit late.
            if (targetTs > 0L && remaining > 2000L) {
                val baseTime = SystemClock.elapsedRealtime() + remaining
                val isArabic =
                        widgetData.getBoolean("is_arabic", false) ||
                                context.resources.configuration.locales[0].language == "ar"

                val activeId =
                        if (isArabic) R.id.prayer_widget_chronometer_end
                        else R.id.prayer_widget_chronometer_start
                val inactiveId =
                        if (isArabic) R.id.prayer_widget_chronometer_start
                        else R.id.prayer_widget_chronometer_end

                views.setChronometer(activeId, baseTime, "%s", true)
                views.setViewVisibility(activeId, android.view.View.VISIBLE)
                views.setViewVisibility(inactiveId, android.view.View.GONE)
            } else {
                // Hide both chronometers — countdown is done or no data
                views.setViewVisibility(
                        R.id.prayer_widget_chronometer_start,
                        android.view.View.GONE
                )
                views.setViewVisibility(R.id.prayer_widget_chronometer_end, android.view.View.GONE)
            }

            // ── tap to launch app ──
            val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            if (launchIntent != null) {
                val pi =
                        PendingIntent.getActivity(
                                context,
                                200,
                                launchIntent,
                                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                views.setOnClickPendingIntent(R.id.prayer_widget_root, pi)
            }

            appWidgetManager.updateAppWidget(id, views)
        }
    }

    // ─── alarm scheduling ────────────────────────────────────

    /**
     * Schedules two alarms:
     * 1. A "safety" alarm 1 s before the prayer time — hides the Chronometer
     * ```
     *     proactively so even if the main alarm is slightly delayed, the user
     *     never sees a negative value.
     * ```
     * 2. The main alarm exactly at the prayer time — triggers Flutter to
     * ```
     *     recalculate the next prayer and re-render the widget.
     * ```
     */
    private fun scheduleAlarms(context: Context, targetTs: Long) {
        if (targetTs <= 0L) {
            Log.w(TAG, "No valid target timestamp — skipping alarms")
            return
        }

        val now = System.currentTimeMillis()
        if (targetTs <= now) {
            Log.w(TAG, "Target already in the past — skipping alarms")
            return
        }

        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

        // ── safety alarm (1 s before prayer) ──
        val safetyTime = (targetTs - 1000L).coerceAtLeast(now + 500L)
        val safetyIntent = buildAlarmIntent(context, ALARM_RC_SAFETY, ALARM_TYPE_SAFETY)
        scheduleExact(alarmManager, safetyTime, safetyIntent)
        Log.d(TAG, "Safety alarm scheduled at ${java.util.Date(safetyTime)}")

        // ── main alarm (at prayer time) ──
        val mainIntent = buildAlarmIntent(context, ALARM_RC_AT_PRAYER, ALARM_TYPE_PRAYER)
        scheduleExact(alarmManager, targetTs, mainIntent)
        Log.d(
                TAG,
                "Main alarm scheduled at ${java.util.Date(targetTs)} (in ${(targetTs - now) / 1000}s)"
        )
    }

    private fun buildAlarmIntent(context: Context, requestCode: Int, type: String): PendingIntent {
        val intent =
                Intent(context, PrayerTimesWidgetProvider::class.java).apply {
                    action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                    putExtra(EXTRA_ALARM_TYPE, type)
                }
        return PendingIntent.getBroadcast(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun scheduleExact(
            alarmManager: AlarmManager,
            triggerAtMillis: Long,
            pi: PendingIntent
    ) {
        try {
            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.M) {
                alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi)
            } else {
                alarmManager.setExact(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi)
            }
        } catch (e: SecurityException) {
            Log.w(TAG, "Exact alarm denied, using inexact: $e")
            alarmManager.set(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi)
        }
    }

    private fun cancelAllAlarms(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        listOf(ALARM_RC_AT_PRAYER, ALARM_RC_SAFETY).forEach { rc ->
            val pi =
                    PendingIntent.getBroadcast(
                            context,
                            rc,
                            Intent(context, PrayerTimesWidgetProvider::class.java).apply {
                                action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                            },
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                    )
            alarmManager.cancel(pi)
        }
    }

    // ─── helpers ─────────────────────────────────────────────

    private fun triggerFlutterUpdate(context: Context) {
        try {
            es.antonborri.home_widget.HomeWidgetBackgroundIntent.getBroadcast(
                            context,
                            android.net.Uri.parse("homeWidgetUpdate://prayer")
                    )
                    .send()
            Log.d(TAG, "Triggered Flutter background callback")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to trigger Flutter update: $e")
        }
    }
}
