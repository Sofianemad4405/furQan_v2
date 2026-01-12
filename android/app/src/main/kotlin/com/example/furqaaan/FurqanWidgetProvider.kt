package com.example.furqaaan

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.util.Log
import android.widget.RemoteViews

class FurqanWidgetProvider : AppWidgetProvider() {
    
    companion object {
        private const val TAG = "FurqanWidget"
        private const val PREFS_NAME = "HomeWidgetPreferences"
    }
    
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }
    
    private fun updateWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        try {
            val widgetData = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val views = RemoteViews(context.packageName, R.layout.furqan_widget)
            
            // Set Prayer Info - safely get strings
            val nextPrayerName = getStringValue(widgetData, "flutter.next_prayer_name", "next_prayer_name", "---")
            val nextPrayerTime = getStringValue(widgetData, "flutter.next_prayer_time", "next_prayer_time", "--:--")
            
            views.setTextViewText(R.id.next_prayer_name, nextPrayerName)
            views.setTextViewText(R.id.next_prayer_time, nextPrayerTime)
            
            // Set Streak - safely get number
            val streak = getNumberValue(widgetData, "flutter.streak_days", "streak_days", 0)
            views.setTextViewText(R.id.streak_value, streak.toString())
            
            // Set Progress - safely get progress value and convert to percentage
            val progressVal = getFloatValue(widgetData, "flutter.daily_progress", "daily_progress", 0.0f)
            val progressInt = (progressVal * 100).toInt().coerceIn(0, 100)
            views.setTextViewText(R.id.progress_percentage, "$progressInt%")
            
            // Set Dhikr - safely get number
            val dhikr = getNumberValue(widgetData, "flutter.dhikr_count", "dhikr_count", 0)
            views.setTextViewText(R.id.dhikr_count, dhikr.toString())
            
            appWidgetManager.updateAppWidget(appWidgetId, views)
            Log.d(TAG, "Widget updated successfully: prayer=$nextPrayerName, streak=$streak, progress=$progressInt%, dhikr=$dhikr")
            
        } catch (e: Exception) {
            Log.e(TAG, "Error updating widget: ${e.message}", e)
            showDefaultWidget(context, appWidgetManager, appWidgetId)
        }
    }
    
    private fun showDefaultWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        try {
            val views = RemoteViews(context.packageName, R.layout.furqan_widget)
            views.setTextViewText(R.id.next_prayer_name, "---")
            views.setTextViewText(R.id.next_prayer_time, "--:--")
            views.setTextViewText(R.id.streak_value, "0")
            views.setTextViewText(R.id.progress_percentage, "0%")
            views.setTextViewText(R.id.dhikr_count, "0")
            appWidgetManager.updateAppWidget(appWidgetId, views)
        } catch (e: Exception) {
            Log.e(TAG, "Error showing default widget: ${e.message}", e)
        }
    }
    
    private fun getStringValue(prefs: android.content.SharedPreferences, flutterKey: String, fallbackKey: String, default: String): String {
        return try {
            // Try flutter prefixed key first (used by home_widget package)
            prefs.getString(flutterKey, null)
                ?: prefs.getString(fallbackKey, null)
                ?: default
        } catch (e: Exception) {
            default
        }
    }
    
    private fun getNumberValue(prefs: android.content.SharedPreferences, flutterKey: String, fallbackKey: String, default: Int): Int {
        return try {
            // Try different data types - Flutter might store as different types
            val allKeys = prefs.all.keys
            val key = if (allKeys.contains(flutterKey)) flutterKey else fallbackKey
            
            val value = prefs.all[key]
            when (value) {
                is Int -> value
                is Long -> value.toInt()
                is Double -> value.toInt()
                is Float -> value.toInt()
                is String -> value.toIntOrNull() ?: default
                else -> default
            }
        } catch (e: Exception) {
            default
        }
    }
    
    private fun getFloatValue(prefs: android.content.SharedPreferences, flutterKey: String, fallbackKey: String, default: Float): Float {
        return try {
            // Try different data types - Flutter might store as different types
            val allKeys = prefs.all.keys
            val key = if (allKeys.contains(flutterKey)) flutterKey else fallbackKey
            
            val value = prefs.all[key]
            when (value) {
                is Float -> value
                is Double -> value.toFloat()
                is Int -> value.toFloat()
                is Long -> value.toFloat()
                is String -> value.toFloatOrNull() ?: default
                else -> default
            }
        } catch (e: Exception) {
            default
        }
    }
}
