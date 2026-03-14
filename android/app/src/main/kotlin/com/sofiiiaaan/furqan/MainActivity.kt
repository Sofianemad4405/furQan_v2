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

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, FONT_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "loadFont" -> {
                    val fontName = call.argument<String>("fontName")
                    if (fontName == null) {
                        result.error("INVALID_ARGS", "fontName is required", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val stream = applicationContext.assets.open("uthmani_fonts/$fontName")
                        val bytes = stream.readBytes()
                        stream.close()
                        result.success(bytes)
                    } catch (e: Exception) {
                        result.error("FONT_LOAD_ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
