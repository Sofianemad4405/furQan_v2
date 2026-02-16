package com.sofiiiaaan.furqan

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import java.io.File

class AzkarWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.azkar_widget)

            // Load Image
            val imagePath = widgetData.getString("azkar_widget_image", null)
            if (imagePath != null) {
                val imageFile = File(imagePath)
                if (imageFile.exists()) {
                    val bitmap: Bitmap = BitmapFactory.decodeFile(imageFile.absolutePath)
                    views.setImageViewBitmap(R.id.azkar_widget_image, bitmap)
                }
            }

            // Setup Intents for Interactive Background Task
            
            // Increment Counter
            val incrementIntent = HomeWidgetBackgroundIntent.getBroadcast(
                context,
                Uri.parse("azkar://increment")
            )
            views.setOnClickPendingIntent(R.id.azkar_widget_counter, incrementIntent)

            // Next Azkar
            val nextIntent = HomeWidgetBackgroundIntent.getBroadcast(
                context,
                Uri.parse("azkar://next")
            )
            views.setOnClickPendingIntent(R.id.azkar_widget_next, nextIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
