package com.example.chromashift_flutter

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.PowerManager
import android.util.Log

class WallpaperAlarmReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "WallpaperAlarmReceiver"
        private const val WAKE_LOCK_TIMEOUT_MS = 30000L // 30 seconds max
    }

    override fun onReceive(context: Context, intent: Intent?) {
        Log.i(TAG, "Wallpaper alarm triggered! Checking and applying wallpaper...")
        val pendingResult = goAsync()

        val powerManager = context.getSystemService(Context.POWER_SERVICE) as? PowerManager
        val wakeLock = powerManager?.newWakeLock(
            PowerManager.PARTIAL_WAKE_LOCK,
            "ChromaShift:WallpaperAlarmWakeLock"
        )
        wakeLock?.acquire(WAKE_LOCK_TIMEOUT_MS)

        Thread {
            try {
                // Apply wallpaper for the new period
                BackgroundWallpaperScheduler.checkAndApplyCurrentWallpaper(context)
                // Schedule the next transition alarm
                BackgroundWallpaperScheduler.scheduleNextAlarm(context)
            } catch (e: Exception) {
                Log.e(TAG, "Error processing alarm broadcast: ${e.message}", e)
            } finally {
                try {
                    if (wakeLock != null && wakeLock.isHeld) {
                        wakeLock.release()
                    }
                } catch (e: Exception) {
                    Log.w(TAG, "Error releasing wake lock: ${e.message}")
                }
                pendingResult.finish()
            }
        }.start()
    }
}
