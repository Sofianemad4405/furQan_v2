package com.sofian.furqaaan

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.SharedPreferences
import android.os.Bundle
import android.util.Log
import android.view.View
import android.widget.RemoteViews
import com.sofian.furqaaan.R

class FurqanWidgetProvider : AppWidgetProvider() {

    companion object {
        private const val TAG = "FurqanWidget"
        private const val PREFS_NAME = "HomeWidgetPreferences"
    }

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onAppWidgetOptionsChanged(context: Context, appWidgetManager: AppWidgetManager, appWidgetId: Int, newOptions: Bundle) {
        updateWidget(context, appWidgetManager, appWidgetId)
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
    }

    private fun updateWidget(context: Context, appWidgetManager: AppWidgetManager, appWidgetId: Int) {
        try {
            val widgetData = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val views = RemoteViews(context.packageName, R.layout.furqan_widget)

            val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            val minWidth = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
            val minHeight = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT)

            // 1. Next Prayer Card
            val nextName = getStringValue(widgetData, "flutter.next_prayer_name", "---")
            val nextTime = getStringValue(widgetData, "flutter.next_prayer_time", "--:--")
            views.setTextViewText(R.id.next_prayer_name, nextName)
            views.setTextViewText(R.id.next_prayer_time, nextTime)

            // 2. All Prayer Times
            views.setTextViewText(R.id.time_fajr, getStringValue(widgetData, "flutter.fajr_time", "--:--"))
            views.setTextViewText(R.id.time_dhuhr, getStringValue(widgetData, "flutter.dhuhr_time", "--:--"))
            views.setTextViewText(R.id.time_asr, getStringValue(widgetData, "flutter.asr_time", "--:--"))
            views.setTextViewText(R.id.time_maghrib, getStringValue(widgetData, "flutter.maghrib_time", "--:--"))
            views.setTextViewText(R.id.time_isha, getStringValue(widgetData, "flutter.isha_time", "--:--"))

            // 3. Highlighting
            val nextIndex = getNumberValue(widgetData, "flutter.next_prayer_index", -1)
            highlightRow(views, nextIndex)

            // 4. Adaptive Visibility
            views.setViewVisibility(R.id.header_container, if (minHeight < 90) View.GONE else View.VISIBLE)
            views.setViewVisibility(R.id.mosque_container, if (minWidth < 200) View.GONE else View.VISIBLE)

            if (minHeight < 130 || minWidth < 140) {
                views.setViewVisibility(R.id.extra_info_container, View.GONE)
            } else {
                views.setViewVisibility(R.id.extra_info_container, View.VISIBLE)
                val streak = getNumberValue(widgetData, "flutter.streak_days", 0)
                val progressVal = getFloatValue(widgetData, "flutter.daily_progress", 0.0f)
                val percent = (progressVal * 100).toInt().coerceIn(0, 100)
                views.setTextViewText(R.id.streak_text, "Streak: $streak")
                views.setTextViewText(R.id.progress_text, "$percent% Done")
            }

            // 5. Click Action
            val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            if (intent != null) {
                val pendingIntent = PendingIntent.getActivity(
                    context, 100, intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        } catch (e: Exception) {
            Log.e(TAG, "Update error: ${e.message}")
            try {
                appWidgetManager.updateAppWidget(appWidgetId, RemoteViews(context.packageName, R.layout.furqan_widget))
            } catch (inner: Exception) {}
        }
    }

    private fun highlightRow(views: RemoteViews, index: Int) {
        val labels = intArrayOf(R.id.label_fajr, R.id.label_dhuhr, R.id.label_asr, R.id.label_maghrib, R.id.label_isha)
        val times = intArrayOf(R.id.time_fajr, R.id.time_dhuhr, R.id.time_asr, R.id.time_maghrib, R.id.time_isha)
        
        for (i in 0..4) {
            views.setTextColor(labels[i], 0x80FFFFFF.toInt())
            views.setTextColor(times[i], 0xFFFFFFFF.toInt())
        }
        
        if (index in 0..4) {
            views.setTextColor(labels[index], 0xFF34D399.toInt())
            views.setTextColor(times[index], 0xFF34D399.toInt())
        }
    }

    private fun getStringValue(prefs: SharedPreferences, key: String, default: String): String {
        return try {
            prefs.all[key]?.toString() ?: default
        } catch (e: Exception) { default }
    }

    private fun getNumberValue(prefs: SharedPreferences, key: String, default: Int): Int {
        return try {
            when (val v = prefs.all[key]) {
                is Int -> v
                is Long -> v.toInt()
                is Float -> v.toInt()
                is Double -> v.toInt()
                is String -> v.toIntOrNull() ?: default
                else -> default
            }
        } catch (e: Exception) { default }
    }

    private fun getFloatValue(prefs: SharedPreferences, key: String, default: Float): Float {
        return try {
            when (val v = prefs.all[key]) {
                is Float -> v
                is Double -> v.toFloat()
                is Int -> v.toFloat()
                is Long -> v.toFloat()
                is String -> v.toFloatOrNull() ?: default
                else -> default
            }
        } catch (e: Exception) { default }
    }
}
