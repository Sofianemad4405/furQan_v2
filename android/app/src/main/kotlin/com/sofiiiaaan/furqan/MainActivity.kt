package com.sofiiiaaan.furqan

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.os.Build
import android.os.Bundle
import androidx.core.view.WindowCompat
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : AudioServiceActivity() {
    private val CHANNEL = "com.sofiiiaaan.furqan/widget"
    private val FONT_CHANNEL = "com.sofiiiaaan.furqan/fonts"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Enable edge-to-edge for Android 15+ compatibility
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            WindowCompat.setDecorFitsSystemWindows(window, false)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getPrayerWidgetIds") {
                val context = applicationContext
                val appWidgetManager = AppWidgetManager.getInstance(context)
                val ids = appWidgetManager.getAppWidgetIds(
                    ComponentName(context, PrayerTimesWidgetProvider::class.java)
                )
                result.success(ids.toList())
            } else {
                result.notImplemented()
            }
        }

        // Channel for loading QCF2 font files from the install-time asset pack.
        // The fonts live in android/uthmanifonts/src/main/assets/ and are
        // accessible via the standard AssetManager after install-time delivery.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, FONT_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "loadFont") {
                val fileName = call.argument<String>("fileName")
                if (fileName == null) {
                    result.error("INVALID_ARG", "fileName is required", null)
                    return@setMethodCallHandler
                }
                try {
                    val bytes = applicationContext.assets.open(fileName).use { it.readBytes() }
                    result.success(bytes)
                } catch (e: Exception) {
                    result.error("LOAD_FAILED", "Failed to load font: $fileName", e.message)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
