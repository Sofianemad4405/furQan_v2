package com.example.furqaaan

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.SharedPreferences
import android.util.Log
import android.widget.RemoteViews
import com.example.furqaaan.R

class FurqanWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            try {
                // The home_widget plugin saves data into a shared preference file usually named "HomeWidgetPreferences"
                val widgetData = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
                
                val views = RemoteViews(context.packageName, R.layout.furqan_widget).apply {
                    
                    // Set Prayer Info
                    setTextViewText(R.id.next_prayer_name, widgetData.getString("next_prayer_name", "---"))
                    setTextViewText(R.id.next_prayer_time, widgetData.getString("next_prayer_time", "--:--"))
                    
                    // Set Streak - Safely handle possible types (int or long)
                    val streak = try {
                         widgetData.getInt("streak_days", 0)
                    } catch (e: Exception) {
                         widgetData.getLong("streak_days", 0L).toInt()
                    }
                    setTextViewText(R.id.streak_value, streak.toString())
                    
                    // Set Progress - Safely handle float/double
                    val progressVal = try {
                        widgetData.getFloat("daily_progress", 0.0f)
                    } catch (e: Exception) {
                        try {
                            widgetData.getString("daily_progress", "0")?.toFloat() ?: 0f
                        } catch (e2: Exception) { 0f }
                    }
                    val progressInt = (progressVal * 100).toInt()
                    setTextViewText(R.id.progress_percentage, "$progressInt%")
                    
                    // Set Dhikr
                    val dhikr = try {
                        widgetData.getInt("dhikr_count", 0)
                    } catch (e: Exception) {
                        widgetData.getLong("dhikr_count", 0L).toInt()
                    }
                    setTextViewText(R.id.dhikr_count, dhikr.toString())
                }

                appWidgetManager.updateAppWidget(appWidgetId, views)
            } catch (e: Exception) {
                Log.e("FurqanWidget", "Error updating widget: ${e.message}")
            }
        }
    }
}
