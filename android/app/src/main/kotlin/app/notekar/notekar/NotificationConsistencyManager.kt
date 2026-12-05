package app.notekar.notekar

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build

object NotificationConsistencyManager {

    const val CHANNEL_HIGH_ONGOING = "notekar_high_ongoing"
    const val CHANNEL_DEFAULT_REMINDERS = "notekar_default_reminders"
    const val CHANNEL_LOW_WISDOM = "notekar_low_wisdom"
    const val CHANNEL_QUICK_LOG = "notekar_quick_log"
    const val CHANNEL_REFLECTION_ALARMS = "notekar_reflection_alarms"

    fun setupChannels(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val notificationManager = context.getSystemService(NotificationManager::class.java)

            // Channel 1 (Low): Ongoing Session (Silent & persistent while active)
            val highChannel = NotificationChannel(
                CHANNEL_HIGH_ONGOING,
                "Ongoing Session",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Active session tracking"
                setShowBadge(false)
                enableVibration(false)
                setSound(null, null)
            }

            // Channel 2 (Default): Reminders & Backups
            val defaultChannel = NotificationChannel(
                CHANNEL_DEFAULT_REMINDERS,
                "Reminders & Backups",
                NotificationManager.IMPORTANCE_DEFAULT
            ).apply {
                description = "Daily reminders and background syncs"
            }

            // Channel 3 (Low): App Notices & Bulletins
            val lowChannel = NotificationChannel(
                CHANNEL_LOW_WISDOM,
                "App Notices & Bulletins",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Official updates, advisories, and bulletin notices"
            }

            // Channel 4 (High): Quick Log on Unlock
            val quickLogChannel = NotificationChannel(
                CHANNEL_QUICK_LOG,
                "Quick Log on Unlock",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Interactive prompt to quickly log notes or checkpoints upon unlocking device"
                enableVibration(true)
                setShowBadge(false)
                lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
            }

            // Channel 5 (High): Time Reflection Alarms
            val reflectionChannel = NotificationChannel(
                CHANNEL_REFLECTION_ALARMS,
                "Time Reflection Alarms",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Full-screen hourly mindfulness & time reflection alerts"
                enableLights(true)
                enableVibration(true)
                lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
            }

            notificationManager?.createNotificationChannel(highChannel)
            notificationManager?.createNotificationChannel(defaultChannel)
            notificationManager?.createNotificationChannel(lowChannel)
            notificationManager?.createNotificationChannel(quickLogChannel)
            notificationManager?.createNotificationChannel(reflectionChannel)
        }
    }
}
