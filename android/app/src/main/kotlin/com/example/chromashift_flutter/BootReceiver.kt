package com.example.chromashift_flutter

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class BootReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "ChromaShiftBootReceiver"
    }

    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action
        if (action == Intent.ACTION_BOOT_COMPLETED || action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            Log.i(TAG, "Device boot or package update detected. Restoring wallpaper schedule...")
            val pendingResult = goAsync()

            Thread {
                try {
                    BackgroundWallpaperScheduler.checkAndApplyCurrentWallpaper(context)
                    BackgroundWallpaperScheduler.scheduleNextAlarm(context)
                } catch (e: Exception) {
                    Log.e(TAG, "Error restoring schedule on boot: ${e.message}", e)
                } finally {
                    pendingResult.finish()
                }
            }.start()
        }
    }
}
