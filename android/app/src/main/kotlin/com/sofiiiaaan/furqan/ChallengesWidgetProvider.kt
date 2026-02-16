package com.sofiiiaaan.furqan

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.SharedPreferences
import android.os.Bundle
import android.util.Log
import android.view.View
import android.widget.RemoteViews
import com.sofiiiaaan.furqan.R

class ChallengesWidgetProvider : AppWidgetProvider() {
    
    companion object {
        private const val TAG = "ChallengesWidget"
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
            val views = RemoteViews(context.packageName, R.layout.challenges_widget)
            
            val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            val minHeight = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT)

            // Load Challenge Data
            val challenge1Title = getStringValue(widgetData, "flutter.challenge_1_title", "Read 10 Ayahs")
            val challenge1Progress = getStringValue(widgetData, "flutter.challenge_1_progress", "0/10")
            val challenge1Complete = getBoolValue(widgetData, "flutter.challenge_1_complete", false)
            
            val challenge2Title = getStringValue(widgetData, "flutter.challenge_2_title", "Make 5 Adhkar")
            val challenge2Progress = getStringValue(widgetData, "flutter.challenge_2_progress", "0/5")
            val challenge2Complete = getBoolValue(widgetData, "flutter.challenge_2_complete", false)
            
            val challenge3Title = getStringValue(widgetData, "flutter.challenge_3_title", "Listen to Quran")
            val challenge3Progress = getStringValue(widgetData, "flutter.challenge_3_progress", "0/15")
            val challenge3Complete = getBoolValue(widgetData, "flutter.challenge_3_complete", false)
            
            val completedCount = getNumberValue(widgetData, "flutter.challenges_completed", 0)

            // Update UI
            views.setTextViewText(R.id.progress_count, "$completedCount/3")
            
            views.setTextViewText(R.id.challenge_1_title, challenge1Title)
            views.setTextViewText(R.id.challenge_1_progress, challenge1Progress)
            views.setImageViewResource(R.id.challenge_1_icon, if (challenge1Complete) R.drawable.ic_challenge_complete else R.drawable.ic_challenge_pending)
            
            views.setTextViewText(R.id.challenge_2_title, challenge2Title)
            views.setTextViewText(R.id.challenge_2_progress, challenge2Progress)
            views.setImageViewResource(R.id.challenge_2_icon, if (challenge2Complete) R.drawable.ic_challenge_complete else R.drawable.ic_challenge_pending)
            
            views.setTextViewText(R.id.challenge_3_title, challenge3Title)
            views.setTextViewText(R.id.challenge_3_progress, challenge3Progress)
            views.setImageViewResource(R.id.challenge_3_icon, if (challenge3Complete) R.drawable.ic_challenge_complete else R.drawable.ic_challenge_pending)

            val motivationText = when {
                completedCount >= 3 -> "🎉 All complete! MashaAllah!"
                completedCount == 2 -> "Almost there! One left! 💪"
                completedCount == 1 -> "Great start! Keep going! ⭐"
                else -> "Start your journey today! 🌟"
            }
            views.setTextViewText(R.id.challenges_footer, motivationText)

            val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            if (intent != null) {
                val pendingIntent = PendingIntent.getActivity(
                    context, 101, intent, 
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.challenges_widget_root, pendingIntent)
            }

            views.setViewVisibility(R.id.challenges_footer, if (minHeight < 120) View.GONE else View.VISIBLE)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        } catch (e: Exception) {
            Log.e(TAG, "Error: ${e.message}")
            try {
                appWidgetManager.updateAppWidget(appWidgetId, RemoteViews(context.packageName, R.layout.challenges_widget))
            } catch (inner: Exception) {}
        }
    }
    
    private fun getStringValue(prefs: SharedPreferences, key: String, default: String): String {
        return try {
            val value = prefs.all[key] ?: prefs.getString(key, null)
            value?.toString() ?: default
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
    
    private fun getBoolValue(prefs: SharedPreferences, key: String, default: Boolean): Boolean {
        return try {
            when (val v = prefs.all[key]) {
                is Boolean -> v
                is Int -> v == 1
                is Long -> v == 1L
                is String -> v.lowercase() == "true" || v == "1"
                else -> default
            }
        } catch (e: Exception) { default }
    }
}
