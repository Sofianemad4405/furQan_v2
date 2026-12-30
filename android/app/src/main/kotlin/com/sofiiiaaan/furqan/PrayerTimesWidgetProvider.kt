package com.sofiiiaaan.furqan

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.text.SpannableStringBuilder
import android.text.style.ForegroundColorSpan
import android.text.style.RelativeSizeSpan
import android.os.SystemClock
import android.util.Log
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONException

/** The alarm selects the name, highlight and countdown for the same upcoming prayer. */
class PrayerTimesWidgetProvider : HomeWidgetProvider() {

    companion object {
        private const val TAG = "PrayerTimesWidget"
        private const val ALARM_RC_AT_PRAYER = 9876
        // Cancel the old pre-prayer alarm on upgrade. Two idle alarms a second
        // apart can cause Android to defer the actual transition.
        private const val ALARM_RC_SAFETY = 9877
        private const val EXTRA_ALARM_TYPE = "alarm_type"
        private const val ALARM_TYPE_PRAYER = "prayer_reached"
        private val icons = intArrayOf(
            R.id.prayer_icon_0, R.id.prayer_icon_1, R.id.prayer_icon_2,
            R.id.prayer_icon_3, R.id.prayer_icon_4,
        )
        private val cells = intArrayOf(
            R.id.prayer_0, R.id.prayer_1, R.id.prayer_2, R.id.prayer_3, R.id.prayer_4,
        )
    }

    // ─── lifecycle callbacks ─────────────────────────────────

    override fun onUpdate(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetIds: IntArray,
            widgetData: SharedPreferences,
    ) {
        Log.d(TAG, "onUpdate called for ${appWidgetIds.size} widget(s)")
        if (appWidgetIds.isEmpty()) return
        refreshAllWidgets(context, appWidgetManager, appWidgetIds, widgetData)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        cancelAlarm(context, ALARM_RC_AT_PRAYER)
        cancelAlarm(context, ALARM_RC_SAFETY)
        Log.d(TAG, "Last widget removed, alarms cancelled")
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

        if (alarmType == ALARM_TYPE_PRAYER) {
            refreshAllWidgets(context, appWidgetManager, ids, widgetData)
        }
    }

    private fun refreshAllWidgets(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetIds: IntArray,
            widgetData: SharedPreferences,
    ) {
        cancelAlarm(context, ALARM_RC_SAFETY)
        val now = System.currentTimeMillis()
        val raw = widgetData.getString("prayer_widget_schedule", null)
        val selection = try {
            selectPrayer(raw, now)
        } catch (error: JSONException) {
            Log.w(TAG, "Invalid widget schedule", error)
            null
        }
        if (selection == null || selection.refill) triggerFlutterUpdate(context)
        if (selection == null) {
            // A delayed refill must not leave a negative countdown on the launcher.
            val expired = RemoteViews(context.packageName, R.layout.prayer_times_widget)
            expired.setChronometer(R.id.prayer_widget_chronometer, 0L, null, false)
            expired.setViewVisibility(R.id.prayer_widget_chronometer, android.view.View.GONE)
            expired.setTextViewText(R.id.next_prayer, "")
            appWidgetManager.partiallyUpdateAppWidget(appWidgetIds, expired)
            return
        }
        val (today, upcoming) = selection
        val target = upcoming.getLong("timestamp")
        val name = upcoming.getString("name")
        val arabic = today.getBoolean("arabic")
        // Follow the app language even when the launcher uses another locale.
        val layout = if (arabic) R.layout.prayer_times_widget_ar else R.layout.prayer_times_widget
        val views = RemoteViews(context.packageName, layout)
        val gold = context.getColor(R.color.widget_gold)
        val muted = context.getColor(R.color.widget_muted)
        val white = context.getColor(R.color.widget_white)
        views.setTextViewText(R.id.widget_date, today.getString("date"))
        views.setTextViewText(R.id.widget_city, today.getString("city"))
        views.setTextViewText(R.id.remaining_label, if (arabic) "المتبقي" else "Remaining")
        views.setTextViewText(R.id.next_prayer_label, if (arabic) "الصلاة القادمة" else "Next Prayer")
        val headline = SpannableStringBuilder(name)
        headline.setSpan(ForegroundColorSpan(gold), 0, name.length, 0)
        headline.append("  ").append(upcoming.getString("time"))
        views.setTextViewText(R.id.next_prayer, headline)

        val prayers = today.getJSONArray("prayers")
        cells.forEachIndexed { index, id ->
            val prayer = prayers.getJSONObject(index)
            val prayerName = prayer.getString("name")
            val active = target == prayer.getLong("timestamp")
            val text = SpannableStringBuilder(prayerName).append('\n').append(prayer.getString("time"))
            val start = prayerName.length + 1
            text.setSpan(RelativeSizeSpan(1.25f), start, text.length, 0)
            text.setSpan(ForegroundColorSpan(if (active) gold else white), start, text.length, 0)
            views.setTextViewText(id, text)
            views.setTextColor(id, if (active) gold else muted)
            views.setInt(icons[index], "setColorFilter", if (active) gold else muted)
            views.setInt(
                icons[index], "setBackgroundResource",
                if (active) R.drawable.widget_rule_active else R.drawable.widget_rule_inactive,
            )
        }

        val base = SystemClock.elapsedRealtime() + (target - now)
        views.setChronometer(R.id.prayer_widget_chronometer, base, "%s", true)

        views.setViewVisibility(R.id.prayer_widget_chronometer, android.view.View.VISIBLE)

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

        appWidgetManager.updateAppWidget(appWidgetIds, views)
        val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val alarm = PendingIntent.getBroadcast(
            context,
            ALARM_RC_AT_PRAYER,
            alarmIntent(context).putExtra(EXTRA_ALARM_TYPE, ALARM_TYPE_PRAYER),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        scheduleExact(manager, selection.nextUpdateAt, alarm)
    }

    private fun alarmIntent(context: Context) =
        Intent(context, PrayerTimesWidgetProvider::class.java).apply {
            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
        }

    private fun cancelAlarm(context: Context, requestCode: Int) {
        val alarm = PendingIntent.getBroadcast(
            context,
            requestCode,
            alarmIntent(context),
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        ) ?: return
        val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        manager.cancel(alarm)
        alarm.cancel()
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
            alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi)
        }
    }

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
