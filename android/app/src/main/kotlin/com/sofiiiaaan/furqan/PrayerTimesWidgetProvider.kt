package com.sofiiiaaan.furqan

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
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

class PrayerTimesWidgetProvider : HomeWidgetProvider() {
    private val TAG = "PrayerTimesWidget"
    
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        Log.d(TAG, "onUpdate called for ${appWidgetIds.size} widgets")

        // Small delay to let Flutter re-render the image
        Handler(Looper.getMainLooper()).postDelayed({
            updateWidgetViews(context, appWidgetManager, appWidgetIds, widgetData)
            // Schedule next update when prayer time is reached
            scheduleNextUpdate(context, widgetData)
        }, 500)
    }
    
    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        // Cancel all alarms when last widget is removed
        cancelScheduledUpdate(context)
    }
    
    private fun updateWidgetViews(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        // Check if prayer time has passed
        val targetTimestamp = widgetData.getLong("next_prayer_timestamp", 0L)
        val now = System.currentTimeMillis()
        
        if (targetTimestamp > 0L && now >= targetTimestamp) {
            Log.w(TAG, "Prayer time has passed, triggering Flutter update")
            
            // immediately push an update to hide the chronometer to prevent negative countdown from showing
            renderWidget(context, appWidgetManager, appWidgetIds, widgetData)
            
            // Data is stale, request Flutter to recalculate
            triggerFlutterUpdate(context)
            // Give Flutter some time to update, then refresh widget
            Handler(Looper.getMainLooper()).postDelayed({
                val updatedData = es.antonborri.home_widget.HomeWidgetPlugin.getData(context)
                renderWidget(context, appWidgetManager, appWidgetIds, updatedData)
            }, 2000)
            return
        }
        
        renderWidget(context, appWidgetManager, appWidgetIds, widgetData)
    }
    
    private fun renderWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.prayer_times_widget)

            // Load background image
            val imagePath = widgetData.getString("prayer_widget_image", null)
            if (imagePath != null) {
                val imageFile = File(imagePath)
                if (imageFile.exists()) {
                    val bitmap: Bitmap = BitmapFactory.decodeFile(imageFile.absolutePath)
                    views.setImageViewBitmap(R.id.prayer_widget_image, bitmap)
                }
            }

            // Configure live countdown chronometer
            val targetTimestamp = widgetData.getLong("next_prayer_timestamp", 0L)
            val now = System.currentTimeMillis()
            val remaining = targetTimestamp - now

            if (targetTimestamp > 0L && remaining > 0) {
                val baseTime = SystemClock.elapsedRealtime() + remaining
                val isArabic =
                    widgetData.getBoolean("is_arabic", false) ||
                        context.resources.configuration.locales[0].language == "ar"
                val countdownFormat = if (isArabic) "%s" else "%s"
                val activeChronometerId =
                    if (isArabic) R.id.prayer_widget_chronometer_end else R.id.prayer_widget_chronometer_start
                val inactiveChronometerId =
                    if (isArabic) R.id.prayer_widget_chronometer_start else R.id.prayer_widget_chronometer_end

                views.setChronometer(
                    activeChronometerId,
                    baseTime,
                    countdownFormat,
                    true
                )
                views.setViewVisibility(activeChronometerId, android.view.View.VISIBLE)
                views.setViewVisibility(inactiveChronometerId, android.view.View.GONE)
            } else {
                views.setViewVisibility(R.id.prayer_widget_chronometer_start, android.view.View.GONE)
                views.setViewVisibility(R.id.prayer_widget_chronometer_end, android.view.View.GONE)
            }

            // Launch app on click
            val intent =
                context.packageManager.getLaunchIntentForPackage(context.packageName)

            if (intent != null) {
                val pendingIntent = PendingIntent.getActivity(
                    context,
                    200,
                    intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(
                    R.id.prayer_widget_root,
                    pendingIntent
                )
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
    
    private fun scheduleNextUpdate(context: Context, widgetData: SharedPreferences) {
        val targetTimestamp = widgetData.getLong("next_prayer_timestamp", 0L)
        if (targetTimestamp <= 0L) {
            Log.w(TAG, "No valid next_prayer_timestamp, skipping alarm")
            return
        }
        
        val now = System.currentTimeMillis()
        val triggerTime = targetTimestamp + 5000 // Update 5 seconds after prayer time
        
        if (triggerTime <= now) {
            Log.w(TAG, "Prayer time already passed ($triggerTime <= $now), triggering update now")
            // Prayer time has passed, trigger immediate update via Flutter
            triggerFlutterUpdate(context)
            return
        }
        
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, PrayerTimesWidgetProvider::class.java).apply {
            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
        }
        
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            ALARM_REQUEST_CODE,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        
        // Schedule exact alarm
        try {
            alarmManager.setExact(AlarmManager.RTC_WAKEUP, triggerTime, pendingIntent)
            Log.d(TAG, "Scheduled widget update at ${java.util.Date(triggerTime)} (in ${(triggerTime - now) / 1000}s)")
        } catch (e: SecurityException) {
            Log.w(TAG, "Failed to schedule exact alarm, using inexact: $e")
            alarmManager.set(AlarmManager.RTC_WAKEUP, triggerTime, pendingIntent)
        }
    }
    
    private fun cancelScheduledUpdate(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, PrayerTimesWidgetProvider::class.java).apply {
            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
        }
        
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            ALARM_REQUEST_CODE,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        
        alarmManager.cancel(pendingIntent)
        Log.d(TAG, "Cancelled scheduled widget updates")
    }
    
    private fun triggerFlutterUpdate(context: Context) {
        try {
            // Use home_widget's background update mechanism
            es.antonborri.home_widget.HomeWidgetBackgroundIntent.getBroadcast(
                context,
                android.net.Uri.parse("homeWidgetUpdate://prayer")
            ).send()
            Log.d(TAG, "Triggered Flutter background callback for widget update")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to trigger Flutter update: $e")
        }
    }
    
    companion object {
        private const val ALARM_REQUEST_CODE = 9876
    }
}
