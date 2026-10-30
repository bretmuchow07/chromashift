package com.example.chromashift_flutter

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.chromashift/background"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "syncSchedule" -> {
                    BackgroundWallpaperScheduler.scheduleNextAlarm(context)
                    result.success(true)
                }
                "cancelSchedule" -> {
                    BackgroundWallpaperScheduler.cancelAlarm(context)
                    result.success(true)
                }
                "checkAndApplyNow" -> {
                    BackgroundWallpaperScheduler.checkAndApplyCurrentWallpaper(context)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }
}
