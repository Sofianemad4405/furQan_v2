package com.sofian.furqaaan

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File

class PrayerTimesWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.prayer_times_widget)

            val imagePath = widgetData.getString("prayer_widget_image", null)
            if (imagePath != null) {
                val imageFile = File(imagePath)
                if (imageFile.exists()) {
                    val bitmap: Bitmap = BitmapFactory.decodeFile(imageFile.absolutePath)
                    views.setImageViewBitmap(R.id.prayer_widget_image, bitmap)
                }
            }

            val nextPrayerTimestamp =
                widgetData.getLong("next_prayer_timestamp", 0L)

            val isArabic = widgetData.getBoolean("is_arabic", false)

            val activeChronometerId =
                if (isArabic) R.id.prayer_widget_chronometer_right
                else R.id.prayer_widget_chronometer_left

            val hiddenChronometerId =
                if (isArabic) R.id.prayer_widget_chronometer_left
                else R.id.prayer_widget_chronometer_right

            views.setViewVisibility(hiddenChronometerId, View.GONE)

            if (nextPrayerTimestamp > System.currentTimeMillis()) {

                val nowWall = System.currentTimeMillis()
                val nowElapsed = SystemClock.elapsedRealtime()

                val remaining = nextPrayerTimestamp - nowWall
                val base = nowElapsed + remaining

                if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.N) {
                    views.setChronometerCountDown(activeChronometerId, true)
                }

                views.setChronometer(
                    activeChronometerId,
                    base,
                    null,
                    true
                )

                views.setViewVisibility(activeChronometerId, View.VISIBLE)
            } else {
                views.setViewVisibility(activeChronometerId, View.GONE)
            }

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
}
