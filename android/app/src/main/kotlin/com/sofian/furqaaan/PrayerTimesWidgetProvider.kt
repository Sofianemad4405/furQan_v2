package com.sofian.furqaaan

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File

/**
 * Native Android widget provider for the "Glassy Prayer Times" home-screen widget.
 *
 * Uses the **render-to-image** approach:
 * 1. Flutter renders [GlassyPrayerHomeWidget] to a PNG via `HomeWidget.renderFlutterWidget`.
 * 2. The path is stored under the key `prayer_widget_image` in SharedPreferences.
 * 3. This provider reads the bitmap and pushes it into the [ImageView] defined
 *    in `res/layout/prayer_times_widget.xml`.
 */
class PrayerTimesWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.prayer_times_widget)

            // ── Load rendered image ──
            val imagePath = widgetData.getString("prayer_widget_image", null)
            if (imagePath != null) {
                val imageFile = File(imagePath)
                if (imageFile.exists()) {
                    val bitmap: Bitmap = BitmapFactory.decodeFile(imageFile.absolutePath)
                    views.setImageViewBitmap(R.id.prayer_widget_image, bitmap)
                }
            }

            // ── Tap → open app ──
            val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            if (intent != null) {
                val pendingIntent = PendingIntent.getActivity(
                    context, 200, intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
                views.setOnClickPendingIntent(R.id.prayer_widget_root, pendingIntent)
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
