package app.notekar.notekar

import android.app.Notification
import android.app.PendingIntent
import android.content.Context
import android.os.Build

/**
 * Helper for building active session notifications with Android 16+ (API 36)
 * Live Updates ([Notification.ProgressStyle] + promoted ongoing) and graceful
 * fallbacks for older Android versions.
 */
object NkLiveNotificationHelper {

    /**
     * Builds an ongoing session notification using monochrome [R.drawable.ic_stat_notekar].
     *
     * - API 36+ (Android 16+): Uses [Notification.ProgressStyle] and `setRequestPromotedOngoing(true)`.
     * - API 24-35: Uses determinate `setProgress(100, progress, false)`.
     * - API <24: Standard ongoing notification without progress bar.
     */
    @JvmStatic
    @JvmOverloads
    fun buildSessionNotification(
        context: Context,
        channelId: String,
        title: String,
        contentText: String,
        progress: Int,
        contentIntent: PendingIntent? = null,
        ongoing: Boolean = true,
        whenMillis: Long = System.currentTimeMillis(),
        shortCriticalText: String? = null,
        actions: List<Notification.Action> = emptyList(),
        usesChronometer: Boolean = false,
    ): Notification {
        val clampedProgress = progress.coerceIn(0, 100)

        @Suppress("DEPRECATION")
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, channelId)
        } else {
            Notification.Builder(context)
        }

        builder
            .setSmallIcon(R.drawable.ic_stat_notekar)
            .setContentTitle(title)
            .setContentText(contentText)
            .setOngoing(ongoing)
            .setOnlyAlertOnce(true)
            .setWhen(whenMillis)

        if (contentIntent != null) {
            builder.setContentIntent(contentIntent)
        }
        if (usesChronometer) {
            builder.setUsesChronometer(true)
            builder.setShowWhen(true)
        }
        for (action in actions) {
            builder.addAction(action)
        }

        if (Build.VERSION.SDK_INT >= 36) {
            val progressStyle = Notification.ProgressStyle()
                .setProgress(clampedProgress)
            builder.setStyle(progressStyle)
            try {
                builder.javaClass
                    .getMethod("setRequestPromotedOngoing", Boolean::class.javaPrimitiveType)
                    .invoke(builder, true)
            } catch (_: Throwable) {
                // Method not present on this compileSdk/OEM stub.
            }
            if (!shortCriticalText.isNullOrBlank()) {
                builder.setShortCriticalText(shortCriticalText)
            }
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            builder.setProgress(100, clampedProgress, false)
        }

        return builder.build()
    }
}
