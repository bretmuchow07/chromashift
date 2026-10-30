package com.example.chromashift_flutter

import android.app.AlarmManager
import android.app.PendingIntent
import android.app.WallpaperManager
import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.os.Build
import android.util.Log
import org.json.JSONObject
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import java.util.Calendar
import java.util.Locale

object BackgroundWallpaperScheduler {
    private const val TAG = "ChromaShiftBG"
    private const val PREFS_NAME = "FlutterSharedPreferences"
    private const val STORAGE_KEY = "flutter.chromashift-storage-v1"
    private const val ALARM_REQUEST_CODE = 1001
    const val ACTION_SWITCH_WALLPAPER = "com.example.chromashift.ACTION_SWITCH_WALLPAPER"

    fun scheduleNextAlarm(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val dataStr = prefs.getString(STORAGE_KEY, null)
        if (dataStr == null) {
            Log.d(TAG, "No schedule data found to schedule.")
            return
        }

        try {
            val json = JSONObject(dataStr)
            val isSchedulingEnabled = json.optBoolean("isSchedulingEnabled", true)
            if (!isSchedulingEnabled) {
                Log.d(TAG, "Scheduling disabled. Cancelling alarms.")
                cancelAlarm(context)
                return
            }

            val slots = json.optJSONArray("slots")
            if (slots == null || slots.length() == 0) {
                Log.d(TAG, "No slots found.")
                return
            }

            val now = Calendar.getInstance()
            val nowMillis = now.timeInMillis
            var nearestFutureMillis = Long.MAX_VALUE

            for (i in 0 until slots.length()) {
                val slot = slots.getJSONObject(i)
                val isEnabled = slot.optBoolean("isEnabled", true)
                if (!isEnabled) continue

                val startTimeStr = slot.optString("startTime", "")
                val parts = startTimeStr.split(":")
                if (parts.size >= 2) {
                    val hour = parts[0].toIntOrNull() ?: continue
                    val minute = parts[1].toIntOrNull() ?: continue

                    val candidate = Calendar.getInstance().apply {
                        set(Calendar.HOUR_OF_DAY, hour)
                        set(Calendar.MINUTE, minute)
                        set(Calendar.SECOND, 0)
                        set(Calendar.MILLISECOND, 0)
                    }

                    // If transition time has passed for today, project to tomorrow
                    if (candidate.timeInMillis <= nowMillis + 5000) {
                        candidate.add(Calendar.DAY_OF_YEAR, 1)
                    }

                    if (candidate.timeInMillis < nearestFutureMillis) {
                        nearestFutureMillis = candidate.timeInMillis
                    }
                }
            }

            if (nearestFutureMillis != Long.MAX_VALUE) {
                val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
                if (alarmManager == null) {
                    Log.e(TAG, "AlarmManager service not available.")
                    return
                }

                val intent = Intent(context, WallpaperAlarmReceiver::class.java).apply {
                    action = ACTION_SWITCH_WALLPAPER
                }

                val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                } else {
                    PendingIntent.FLAG_UPDATE_CURRENT
                }

                val pendingIntent = PendingIntent.getBroadcast(
                    context,
                    ALARM_REQUEST_CODE,
                    intent,
                    flags
                )

                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    if (alarmManager.canScheduleExactAlarms()) {
                        alarmManager.setExactAndAllowWhileIdle(
                            AlarmManager.RTC_WAKEUP,
                            nearestFutureMillis,
                            pendingIntent
                        )
                    } else {
                        alarmManager.setAndAllowWhileIdle(
                            AlarmManager.RTC_WAKEUP,
                            nearestFutureMillis,
                            pendingIntent
                        )
                    }
                } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    alarmManager.setExactAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        nearestFutureMillis,
                        pendingIntent
                    )
                } else {
                    alarmManager.setExact(
                        AlarmManager.RTC_WAKEUP,
                        nearestFutureMillis,
                        pendingIntent
                    )
                }

                val triggerDate = Calendar.getInstance().apply { timeInMillis = nearestFutureMillis }
                Log.i(TAG, "Scheduled next wallpaper handoff for: ${triggerDate.time}")
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error scheduling next alarm: ${e.message}", e)
        }
    }

    fun cancelAlarm(context: Context) {
        try {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
            val intent = Intent(context, WallpaperAlarmReceiver::class.java).apply {
                action = ACTION_SWITCH_WALLPAPER
            }
            val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            }
            val pendingIntent = PendingIntent.getBroadcast(
                context,
                ALARM_REQUEST_CODE,
                intent,
                flags
            )
            alarmManager.cancel(pendingIntent)
            Log.i(TAG, "Pending wallpaper alarm cancelled.")
        } catch (e: Exception) {
            Log.e(TAG, "Error cancelling alarm: ${e.message}")
        }
    }

    fun checkAndApplyCurrentWallpaper(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val dataStr = prefs.getString(STORAGE_KEY, null) ?: return

        try {
            val json = JSONObject(dataStr)
            val isSchedulingEnabled = json.optBoolean("isSchedulingEnabled", true)
            if (!isSchedulingEnabled) return

            val slots = json.optJSONArray("slots") ?: return
            val calendar = Calendar.getInstance()
            val nowStr = String.format(Locale.US, "%02d:%02d", calendar.get(Calendar.HOUR_OF_DAY), calendar.get(Calendar.MINUTE))

            var activeSlot: JSONObject? = null
            for (i in 0 until slots.length()) {
                val slot = slots.getJSONObject(i)
                val isEnabled = slot.optBoolean("isEnabled", true)
                if (!isEnabled) continue

                val start = slot.optString("startTime", "")
                val end = slot.optString("endTime", "")

                if (isTimeInSlot(nowStr, start, end)) {
                    activeSlot = slot
                    break
                }
            }

            if (activeSlot != null) {
                val wallpapers = activeSlot.optJSONArray("wallpapers")
                if (wallpapers != null && wallpapers.length() > 0) {
                    var activeIndex = activeSlot.optInt("activeWallpaperIndex", 0)
                    if (activeIndex < 0 || activeIndex >= wallpapers.length()) {
                        activeIndex = 0
                    }
                    val wallpaperObj = wallpapers.getJSONObject(activeIndex)
                    val wpId = wallpaperObj.optString("id", "")
                    val wpUrl = wallpaperObj.optString("url", "")
                    val lastSetId = json.optString("lastSetWallpaperId", "")

                    if (wpId.isNotEmpty() && wpId != lastSetId) {
                        Log.i(TAG, "Applying background wallpaper for slot '${activeSlot.optString("name")}' - $wpUrl")
                        applyWallpaper(context, wpUrl) { success ->
                            if (success) {
                                try {
                                    json.put("lastSetWallpaperId", wpId)
                                    prefs.edit().putString(STORAGE_KEY, json.toString()).apply()
                                    Log.i(TAG, "Wallpaper updated successfully in background.")
                                } catch (e: Exception) {
                                    Log.e(TAG, "Failed to persist lastSetWallpaperId: ${e.message}")
                                }
                            }
                        }
                    } else {
                        Log.d(TAG, "Wallpaper already active ($wpId). No update needed.")
                    }
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error in checkAndApplyCurrentWallpaper: ${e.message}", e)
        }
    }

    private fun isTimeInSlot(now: String, start: String, end: String): Boolean {
        if (start == end) return false
        return if (start < end) {
            now >= start && now < end
        } else {
            now >= start || now < end
        }
    }

    private fun applyWallpaper(context: Context, url: String, onComplete: (Boolean) -> Unit) {
        Thread {
            var success = false
            try {
                val wallpaperManager = WallpaperManager.getInstance(context)
                if (url.startsWith("http://") || url.startsWith("https://")) {
                    val connection = URL(url).openConnection() as HttpURLConnection
                    connection.doInput = true
                    connection.connectTimeout = 10000
                    connection.readTimeout = 10000
                    connection.connect()
                    val inputStream = connection.inputStream
                    val bitmap = BitmapFactory.decodeStream(inputStream)
                    inputStream.close()
                    if (bitmap != null) {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                            wallpaperManager.setBitmap(bitmap, null, true, WallpaperManager.FLAG_SYSTEM)
                        } else {
                            wallpaperManager.setBitmap(bitmap)
                        }
                        success = true
                    }
                } else {
                    val file = File(url)
                    if (file.exists()) {
                        val bitmap = BitmapFactory.decodeFile(file.absolutePath)
                        if (bitmap != null) {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                                wallpaperManager.setBitmap(bitmap, null, true, WallpaperManager.FLAG_SYSTEM)
                            } else {
                                wallpaperManager.setBitmap(bitmap)
                            }
                            success = true
                        }
                    } else {
                        Log.e(TAG, "Wallpaper file does not exist: $url")
                    }
                }
            } catch (e: Exception) {
                Log.e(TAG, "Failed setting wallpaper: ${e.message}")
            }
            onComplete(success)
        }.start()
    }
}
