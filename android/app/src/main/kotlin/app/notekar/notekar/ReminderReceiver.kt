package app.notekar.notekar

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import androidx.core.app.NotificationCompat
import org.json.JSONObject
import java.util.Calendar

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent == null) return
        val action = intent.action
        if (action == Intent.ACTION_BOOT_COMPLETED ||
            action == Intent.ACTION_MY_PACKAGE_REPLACED ||
            action == "android.intent.action.QUICKBOOT_POWERON" ||
            action == "com.htc.intent.action.QUICKBOOT_POWERON"
        ) {
            rescheduleAll(context)
            return
        }

        if (action == ACTION_DAILY_MAINTENANCE) {
            scheduleDailyMaintenance(context)
            val powerManager = context.getSystemService(Context.POWER_SERVICE) as? android.os.PowerManager
            val batteryStatus = context.registerReceiver(null, android.content.IntentFilter(Intent.ACTION_BATTERY_CHANGED))
            val plugged = batteryStatus?.getIntExtra(android.os.BatteryManager.EXTRA_PLUGGED, 0) ?: 0
            val isCharging = plugged != 0
            val isInteractive = powerManager?.isInteractive ?: true
            val isDeviceIdle = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                powerManager?.isDeviceIdleMode ?: false
            } else {
                false
            }

            // Midnight Maintenance Doze Harmony: If device is in deep Doze on nightstand, avoid heavy wakeups
            if (isDeviceIdle && !isCharging && !isInteractive) {
                return
            }

            try {
                UnlockReceiver.updateUnlockReceiver(context)
            } catch (_: Exception) {}
            val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            prefs.edit().putLong("flutter.notekar.last_midnight_maintenance_ms", System.currentTimeMillis()).apply()
            return
        }

        val id = intent.getStringExtra(EXTRA_ID) ?: return
        val title = intent.getStringExtra(EXTRA_TITLE) ?: "NoteKar Reminder"
        val body = intent.getStringExtra(EXTRA_BODY) ?: "Time to log a moment!"
        val type = intent.getStringExtra(EXTRA_TYPE) ?: "daily"
        val isTest = id.contains("test") || id.endsWith("_test")

        if (isTest) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit().remove(id).apply()
        }

        // Active hours check for recurring reflection alarms
        if (type == "reflection" && !isTest) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val jsonStr = prefs.getString(id, null)
            if (jsonStr != null) {
                try {
                    val json = JSONObject(jsonStr)
                    val startH = json.optInt("startHour", 9)
                    val startM = json.optInt("startMinute", 0)
                    val endH = json.optInt("endHour", 22)
                    val endM = json.optInt("endMinute", 0)
                    val nowCal = Calendar.getInstance()
                    val nowMinutes =
                        nowCal.get(Calendar.HOUR_OF_DAY) * 60 + nowCal.get(Calendar.MINUTE)
                    val startMinutes = startH * 60 + startM
                    val endMinutes = endH * 60 + endM

                    var isOutside = false
                    if (startMinutes <= endMinutes) {
                        if (nowMinutes < startMinutes || nowMinutes > endMinutes) {
                            isOutside = true
                        }
                    } else {
                        if (nowMinutes > endMinutes && nowMinutes < startMinutes) {
                            isOutside = true
                        }
                    }

                    if (isOutside) {
                        scheduleAlarm(context, id, json)
                        return
                    }
                } catch (_: Exception) {
                }
            }
        }

        showNotification(context, id, title, body)

        // Reschedule next occurrence ONLY for real recurring alarms (never for test alarms)
        if (!isTest && (type == "daily" || type == "weekly" || type == "monthly" || type == "reflection")) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val jsonStr = prefs.getString(id, null)
            if (jsonStr != null) {
                try {
                    val json = JSONObject(jsonStr)
                    val delaySec = json.optInt("delaySeconds", 0)
                    if (delaySec <= 0) {
                        scheduleAlarm(context, id, json)
                    }
                } catch (_: Exception) {
                }
            }
        }
    }

    companion object {
        const val PREFS_NAME = "notekar_default_reminders_prefs"
        const val CHANNEL_ID = NotificationConsistencyManager.CHANNEL_DEFAULT_REMINDERS
        const val REFLECTION_CHANNEL_ID = NotificationConsistencyManager.CHANNEL_REFLECTION_ALARMS
        const val NOTIFICATION_ID_BASE = 4000
        const val ACTION_TRIGGER = "app.notekar.notekar.TRIGGER_REMINDER"

        const val EXTRA_ID = "reminder_id"
        const val EXTRA_TITLE = "reminder_title"
        const val EXTRA_BODY = "reminder_body"
        const val EXTRA_TYPE = "reminder_type"

        fun schedule(
            context: Context,
            id: String,
            type: String,
            hour: Int,
            minute: Int,
            daysOfWeek: List<Int>?,
            dayOfMonth: Int?,
            intervalMinutes: Int?,
            delaySeconds: Int? = null,
            startHour: Int? = null,
            startMinute: Int? = null,
            endHour: Int? = null,
            endMinute: Int? = null,
            title: String,
            body: String
        ) {
            val isTest =
                id.contains("test") || id.endsWith("_test") || (delaySeconds != null && delaySeconds > 0)
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val json = JSONObject().apply {
                put("id", id)
                put("type", type)
                put("hour", hour)
                put("minute", minute)
                if (daysOfWeek != null) {
                    put("daysOfWeek", org.json.JSONArray(daysOfWeek))
                }
                if (dayOfMonth != null) {
                    put("dayOfMonth", dayOfMonth)
                }
                if (intervalMinutes != null) {
                    put("intervalMinutes", intervalMinutes)
                }
                if (delaySeconds != null && delaySeconds > 0) {
                    put("delaySeconds", delaySeconds)
                }
                if (startHour != null) put("startHour", startHour)
                if (startMinute != null) put("startMinute", startMinute)
                if (endHour != null) put("endHour", endHour)
                if (endMinute != null) put("endMinute", endMinute)
                put("title", title)
                put("body", body)
            }

            if (!isTest) {
                prefs.edit().putString(id, json.toString()).apply()
            } else {
                prefs.edit().remove(id).apply()
            }

            scheduleAlarm(context, id, json)
        }

        fun cancel(context: Context, id: String) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit().remove(id).apply()

            val alarmManager = context.getSystemService(AlarmManager::class.java)
            if (alarmManager != null) {
                val intent = Intent(context, ReminderReceiver::class.java).apply {
                    action = ACTION_TRIGGER
                }
                val pendingIntent = PendingIntent.getBroadcast(
                    context,
                    id.hashCode(),
                    intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                alarmManager.cancel(pendingIntent)
            }

            try {
                val notificationManager = context.getSystemService(NotificationManager::class.java)
                val notificationId = NOTIFICATION_ID_BASE + Math.abs(id.hashCode() % 1000)
                notificationManager?.cancel(notificationId)
            } catch (_: Exception) {
            }
        }

        const val ACTION_DAILY_MAINTENANCE = "app.notekar.notekar.ACTION_DAILY_MAINTENANCE"
        const val MAINTENANCE_ID = "daily_midnight_maintenance"

        fun scheduleDailyMaintenance(context: Context) {
            val alarmManager = context.getSystemService(AlarmManager::class.java) ?: return
            val intent = Intent(context, ReminderReceiver::class.java).apply {
                action = ACTION_DAILY_MAINTENANCE
            }
            val pendingIntent = PendingIntent.getBroadcast(
                context,
                MAINTENANCE_ID.hashCode(),
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val calendar = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_YEAR, 1)
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 1)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }

            try {
                // Midnight Maintenance Doze Harmony: Use non-wakeup AlarmManager.RTC.
                // Ensures 0 wakeups when on the nightstand; triggers during natural
                // maintenance windows or upon device interaction.
                alarmManager.set(
                    AlarmManager.RTC,
                    calendar.timeInMillis,
                    pendingIntent
                )
            } catch (_: Exception) {}
        }

        fun rescheduleAll(context: Context) {
            scheduleDailyMaintenance(context)
            try {
                UnlockReceiver.updateUnlockReceiver(context)
            } catch (_: Exception) {}
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val keys = prefs.all.keys
            for (key in keys) {
                val jsonStr = prefs.getString(key, null) ?: continue
                try {
                    val json = JSONObject(jsonStr)
                    scheduleAlarm(context, key, json)
                } catch (_: Exception) {
                }
            }
        }

        private fun scheduleAlarm(context: Context, id: String, json: JSONObject) {
            val type = json.optString("type")
            val hour = json.optInt("hour")
            val minute = json.optInt("minute")
            val title = json.optString("title")
            val body = json.optString("body")
            val delaySec = json.optInt("delaySeconds", 0)

            val alarmManager = context.getSystemService(AlarmManager::class.java) ?: return
            val intent = Intent(context, ReminderReceiver::class.java).apply {
                action = ACTION_TRIGGER
                putExtra(EXTRA_ID, id)
                putExtra(EXTRA_TITLE, title)
                putExtra(EXTRA_BODY, body)
                putExtra(EXTRA_TYPE, type)
                addFlags(Intent.FLAG_RECEIVER_FOREGROUND)
                addFlags(Intent.FLAG_INCLUDE_STOPPED_PACKAGES)
            }

            val pendingIntent = PendingIntent.getBroadcast(
                context,
                id.hashCode(),
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val calendar = Calendar.getInstance()
            val now = Calendar.getInstance()

            if (delaySec > 0) {
                calendar.timeInMillis = System.currentTimeMillis() + (delaySec * 1000L)
            } else {
                when (type) {
                    "reflection" -> {
                        val intervalMinutes = json.optInt("intervalMinutes", 60)
                        val startH = json.optInt("startHour", 9)
                        val startM = json.optInt("startMinute", 0)
                        val endH = json.optInt("endHour", 22)
                        val endM = json.optInt("endMinute", 0)

                        val targetCal = Calendar.getInstance()
                        targetCal.timeInMillis =
                            System.currentTimeMillis() + (intervalMinutes * 60L * 1000L)

                        val targetMinutes =
                            targetCal.get(Calendar.HOUR_OF_DAY) * 60 + targetCal.get(Calendar.MINUTE)
                        val startMinutes = startH * 60 + startM
                        val endMinutes = endH * 60 + endM

                        var isOutside = false
                        if (startMinutes <= endMinutes) {
                            if (targetMinutes < startMinutes || targetMinutes > endMinutes) {
                                isOutside = true
                            }
                        } else {
                            if (targetMinutes > endMinutes && targetMinutes < startMinutes) {
                                isOutside = true
                            }
                        }

                        if (isOutside) {
                            targetCal.set(Calendar.HOUR_OF_DAY, startH)
                            targetCal.set(Calendar.MINUTE, startM)
                            targetCal.set(Calendar.SECOND, 0)
                            targetCal.set(Calendar.MILLISECOND, 0)
                            if (targetCal.before(now)) {
                                targetCal.add(Calendar.DAY_OF_YEAR, 1)
                            }
                        }
                        calendar.timeInMillis = targetCal.timeInMillis
                    }

                    "inactivity" -> {
                        val intervalMinutes = json.optInt("intervalMinutes", 60)
                        calendar.timeInMillis =
                            System.currentTimeMillis() + (intervalMinutes * 60L * 1000L)
                    }

                    "daily" -> {
                        calendar.set(Calendar.HOUR_OF_DAY, hour)
                        calendar.set(Calendar.MINUTE, minute)
                        calendar.set(Calendar.SECOND, 0)
                        calendar.set(Calendar.MILLISECOND, 0)
                        if (calendar.before(now)) {
                            calendar.add(Calendar.DAY_OF_YEAR, 1)
                        }
                    }

                    "weekly" -> {
                        val daysArr = json.optJSONArray("daysOfWeek")
                        val days = mutableListOf<Int>()
                        if (daysArr != null) {
                            for (i in 0 until daysArr.length()) {
                                days.add(daysArr.getInt(i))
                            }
                        }
                        if (days.isEmpty()) {
                            days.add(calendar.get(Calendar.DAY_OF_WEEK))
                        }

                        var targetCalendar: Calendar? = null
                        for (day in days) {
                            val tempCal = Calendar.getInstance().apply {
                                set(Calendar.HOUR_OF_DAY, hour)
                                set(Calendar.MINUTE, minute)
                                set(Calendar.SECOND, 0)
                                set(Calendar.MILLISECOND, 0)
                                set(Calendar.DAY_OF_WEEK, day)
                            }
                            if (tempCal.before(now)) {
                                tempCal.add(Calendar.WEEK_OF_YEAR, 1)
                            }
                            if (targetCalendar == null || tempCal.before(targetCalendar)) {
                                targetCalendar = tempCal
                            }
                        }
                        calendar.timeInMillis =
                            targetCalendar?.timeInMillis ?: System.currentTimeMillis()
                    }

                    "monthly" -> {
                        val dayOfMonth = json.optInt("dayOfMonth", 1)
                        val maxDay = calendar.getActualMaximum(Calendar.DAY_OF_MONTH)
                        calendar.set(Calendar.DAY_OF_MONTH, dayOfMonth.coerceIn(1, maxDay))
                        calendar.set(Calendar.HOUR_OF_DAY, hour)
                        calendar.set(Calendar.MINUTE, minute)
                        calendar.set(Calendar.SECOND, 0)
                        calendar.set(Calendar.MILLISECOND, 0)
                        if (calendar.before(now)) {
                            calendar.add(Calendar.MONTH, 1)
                            val nextMaxDay = calendar.getActualMaximum(Calendar.DAY_OF_MONTH)
                            calendar.set(Calendar.DAY_OF_MONTH, dayOfMonth.coerceIn(1, nextMaxDay))
                        }
                    }
                }
            }

            val isEssential = type == "reflection" || delaySec > 0
            val canScheduleExact = if (isEssential && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                alarmManager.canScheduleExactAlarms()
            } else {
                isEssential
            }

            try {
                if (canScheduleExact) {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        alarmManager.setExactAndAllowWhileIdle(
                            AlarmManager.RTC_WAKEUP,
                            calendar.timeInMillis,
                            pendingIntent
                        )
                    } else {
                        alarmManager.setExact(
                            AlarmManager.RTC_WAKEUP,
                            calendar.timeInMillis,
                            pendingIntent
                        )
                    }
                } else {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        alarmManager.setAndAllowWhileIdle(
                            AlarmManager.RTC_WAKEUP,
                            calendar.timeInMillis,
                            pendingIntent
                        )
                    } else {
                        alarmManager.set(
                            AlarmManager.RTC_WAKEUP,
                            calendar.timeInMillis,
                            pendingIntent
                        )
                    }
                }
            } catch (e2: SecurityException) {
                android.util.Log.w(
                    "ReminderReceiver",
                    "Exact alarm access unavailable; scheduling an inexact reminder",
                    e2
                )
                try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        alarmManager.setAndAllowWhileIdle(
                            AlarmManager.RTC_WAKEUP,
                            calendar.timeInMillis,
                            pendingIntent
                        )
                    } else {
                        alarmManager.set(
                            AlarmManager.RTC_WAKEUP,
                            calendar.timeInMillis,
                            pendingIntent
                        )
                    }
                } catch (fallbackError: Exception) {
                    android.util.Log.e(
                        "ReminderReceiver",
                        "Could not schedule reminder, including inexact fallback",
                        fallbackError
                    )
                }
            }
        }

        private fun showNotification(
            context: Context,
            reminderId: String,
            title: String,
            body: String
        ) {
            if (!androidx.core.app.NotificationManagerCompat.from(context).areNotificationsEnabled()) {
                return
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                androidx.core.content.ContextCompat.checkSelfPermission(
                    context,
                    android.Manifest.permission.POST_NOTIFICATIONS
                ) != android.content.pm.PackageManager.PERMISSION_GRANTED
            ) {
                return
            }
            val notificationManager =
                context.getSystemService(NotificationManager::class.java) ?: return
            val isReflection = reminderId.contains("reflection")
            val targetChannelId = if (isReflection) REFLECTION_CHANNEL_ID else CHANNEL_ID
            val soundUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val channelName = if (isReflection) "Time Reflection Alarms" else "Reminders"
                val channelDesc =
                    if (isReflection) "Full-screen hourly mindfulness & time reflection alerts" else "NoteKar logging reminders"
                val channel = NotificationChannel(
                    targetChannelId,
                    channelName,
                    NotificationManager.IMPORTANCE_HIGH
                ).apply {
                    description = channelDesc
                    enableLights(true)
                    enableVibration(true)
                    lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
                    if (isReflection) {
                        setBypassDnd(true)
                        val audioAttributes = AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_ALARM)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                            .build()
                        setSound(soundUri, audioAttributes)
                    }
                }
                notificationManager.createNotificationChannel(channel)
            }

            val notificationId = NOTIFICATION_ID_BASE + Math.abs(reminderId.hashCode() % 1000)

            val openIntent = Intent(context, MainActivity::class.java).apply {
                putExtra(
                    MainActivity.EXTRA_LAUNCH_ACTION,
                    if (isReflection) "reflection" else "moment"
                )
                flags =
                    Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            }
            val openPending = PendingIntent.getActivity(
                context,
                reminderId.hashCode(),
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val dismissIntent = Intent(context, NotificationActionReceiver::class.java).apply {
                action = NotificationActionReceiver.ACTION_DISMISS
                putExtra(NotificationActionReceiver.EXTRA_NOTICE_ID, reminderId)
                putExtra(NotificationActionReceiver.EXTRA_NOTIFICATION_ID, notificationId)
            }
            val dismissPending = PendingIntent.getBroadcast(
                context,
                reminderId.hashCode() + 1,
                dismissIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val builder = NotificationCompat.Builder(context, targetChannelId)
                .setSmallIcon(R.drawable.ic_stat_notekar)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(NotificationCompat.BigTextStyle().bigText(body))
                .setContentIntent(openPending)
                .setAutoCancel(true)
                .setSound(soundUri)
                .setPriority(if (isReflection) NotificationCompat.PRIORITY_MAX else NotificationCompat.PRIORITY_HIGH)
                .setCategory(if (isReflection) NotificationCompat.CATEGORY_ALARM else NotificationCompat.CATEGORY_REMINDER)
                .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
                .setPublicVersion(
                    NotificationCompat.Builder(context, targetChannelId)
                        .setSmallIcon(R.drawable.ic_stat_notekar)
                        .setContentTitle("NoteKar Reminder")
                        .setContentText("Tap to open NoteKar")
                        .setPriority(if (isReflection) NotificationCompat.PRIORITY_MAX else NotificationCompat.PRIORITY_HIGH)
                        .build()
                )
                .setDefaults(NotificationCompat.DEFAULT_ALL)

            if (isReflection) {
                builder.addAction(
                    android.R.drawable.ic_menu_view,
                    "Reflect Now",
                    openPending
                )
            } else {
                builder.addAction(
                    android.R.drawable.ic_menu_edit,
                    "Log Now",
                    openPending
                )
            }

            builder.addAction(
                android.R.drawable.ic_menu_close_clear_cancel,
                "Dismiss",
                dismissPending
            )

            notificationManager.notify(notificationId, builder.build())
        }
    }
}
