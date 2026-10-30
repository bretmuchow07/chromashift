package com.example.chromashift_flutter

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class WallpaperAlarmReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "WallpaperAlarmReceiver"
    }

    override fun onReceive(context: Context, intent: Intent?) {
        Log.i(TAG, "Wallpaper alarm triggered! Checking and applying wallpaper...")
        val pendingResult = goAsync()

        Thread {
            try {
                // Apply wallpaper for the new period
                BackgroundWallpaperScheduler.checkAndApplyCurrentWallpaper(context)
                // Schedule the next transition alarm
                BackgroundWallpaperScheduler.scheduleNextAlarm(context)
            } catch (e: Exception) {
                Log.e(TAG, "Error processing alarm broadcast: ${e.message}", e)
            } finally {
                pendingResult.finish()
            }
        }.start()
    }
}
