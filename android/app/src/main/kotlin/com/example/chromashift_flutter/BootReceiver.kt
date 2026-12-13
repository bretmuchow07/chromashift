package com.example.chromashift_flutter

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.PowerManager
import android.util.Log

class BootReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "ChromaShiftBootReceiver"
        private const val WAKE_LOCK_TIMEOUT_MS = 30000L // 30 seconds max
    }

    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action
        if (action == Intent.ACTION_BOOT_COMPLETED || action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            Log.i(TAG, "Device boot or package update detected. Restoring wallpaper schedule...")
            val pendingResult = goAsync()

            val powerManager = context.getSystemService(Context.POWER_SERVICE) as? PowerManager
            val wakeLock = powerManager?.newWakeLock(
                PowerManager.PARTIAL_WAKE_LOCK,
                "ChromaShift:BootReceiverWakeLock"
            )
            wakeLock?.acquire(WAKE_LOCK_TIMEOUT_MS)

            Thread {
                try {
                    BackgroundWallpaperScheduler.checkAndApplyCurrentWallpaper(context)
                    BackgroundWallpaperScheduler.scheduleNextAlarm(context)
                } catch (e: Exception) {
                    Log.e(TAG, "Error restoring schedule on boot: ${e.message}", e)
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
}
