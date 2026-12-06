package app.notekar.notekar

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import android.widget.Toast
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class SobrietyWidgetProvider : AppWidgetProvider() {

    override fun onReceive(context: Context, intent: Intent?) {
        super.onReceive(context, intent)
        if (intent == null) return
        val action = intent.action
        if (action == NoteKarWidgetProvider.ACTION_LOG_BG) {
            val logType = intent.getStringExtra(NoteKarWidgetProvider.EXTRA_LOG_TYPE) ?: return
            val note = intent.getStringExtra("note") ?: ""

            if (note.contains("#relapse")) {
                val widgetPrefs = context.getSharedPreferences(
                    NoteKarWidgetProvider.PREFS_NAME,
                    Context.MODE_PRIVATE
                )
                val sobrietyEnabled = widgetPrefs.getBoolean(
                    NoteKarWidgetProvider.KEY_SOBRIETY_ENABLED,
                    false
                )
                // P0 Safety Invariant: Never write relapse moments or reset streak when sobriety is disabled
                if (!sobrietyEnabled) {
                    return
                }

                // 2-step reset confirmation guard (must tap twice within 5 seconds)
                val now = System.currentTimeMillis()
                val pendingResetTs = widgetPrefs.getLong(KEY_RESET_PENDING_TS, 0L)
                if (now - pendingResetTs > 5_000L) {
                    widgetPrefs.edit().putLong(KEY_RESET_PENDING_TS, now).apply()
                    Toast.makeText(
                        context,
                        "Tap again within 5s to confirm streak reset",
                        Toast.LENGTH_SHORT
                    ).show()
                    updateAllWidgets(context)
                    return
                }

                widgetPrefs.edit().remove(KEY_RESET_PENDING_TS).apply()
                NoteKarWidgetProvider.performBackgroundLog(context, logType, note = note)
                val timeFormat = SimpleDateFormat("h:mm a", Locale.getDefault())
                val timeStr = timeFormat.format(Date())
                widgetPrefs.edit()
                    .putString(NoteKarWidgetProvider.KEY_STREAK_DAYS, "0h Clean")
                    .putString(NoteKarWidgetProvider.KEY_LAST_RELAPSE_TIME, timeStr)
                    .putLong(NoteKarWidgetProvider.KEY_SOBRIETY_START_TS, now)
                    .apply()
                updateAllWidgets(context)
            } else {
                NoteKarWidgetProvider.performBackgroundLog(context, logType, note = note)
            }
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        appWidgetIds.forEach { appWidgetId ->
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: android.os.Bundle
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        updateWidget(context, appWidgetManager, appWidgetId)
    }

    companion object {
        private const val KEY_RESET_PENDING_TS = "sobriety_reset_pending_ts"

        fun launchIntent(
            context: Context,
            requestCode: Int,
            actionName: String,
            launchAction: String
        ): PendingIntent {
            val intent = Intent(context, MainActivity::class.java).apply {
                action = actionName
                putExtra(MainActivity.EXTRA_LAUNCH_ACTION, launchAction)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            return PendingIntent.getActivity(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        fun launchBackgroundLogIntent(
            context: Context,
            requestCode: Int,
            logType: String,
            note: String = ""
        ): PendingIntent {
            val intent = Intent(context, SobrietyWidgetProvider::class.java).apply {
                action = NoteKarWidgetProvider.ACTION_LOG_BG
                putExtra(NoteKarWidgetProvider.EXTRA_LOG_TYPE, logType)
                if (note.isNotEmpty()) {
                    putExtra("note", note)
                }
            }
            return PendingIntent.getBroadcast(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        fun launchQuickNoteActivityIntent(
            context: Context,
            requestCode: Int
        ): PendingIntent {
            val intent = Intent(context, QuickNoteActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
            }
            return PendingIntent.getActivity(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        fun updateWidget(
            context: Context,
            manager: AppWidgetManager,
            appWidgetId: Int
        ) {
            try {
                val prefs = context.getSharedPreferences(
                    NoteKarWidgetProvider.PREFS_NAME,
                    Context.MODE_PRIVATE
                )

                val sobrietyEnabled = prefs.getBoolean(
                    NoteKarWidgetProvider.KEY_SOBRIETY_ENABLED,
                    false
                )
                val rawStreakDays =
                    prefs.getString(NoteKarWidgetProvider.KEY_STREAK_DAYS, "0h") ?: "0h"
                val streakDays = rawStreakDays.replace(" Clean", "").replace(" clean", "").trim()
                val streakMilestone =
                    prefs.getString(NoteKarWidgetProvider.KEY_STREAK_MILESTONE, "") ?: ""
                val lastRelapseTime =
                    prefs.getString(NoteKarWidgetProvider.KEY_LAST_RELAPSE_TIME, "") ?: ""
                val sobrietyStartTs =
                    prefs.getLong(NoteKarWidgetProvider.KEY_SOBRIETY_START_TS, 0L)
                val pendingResetTs = prefs.getLong(KEY_RESET_PENDING_TS, 0L)
                val isConfirmPending = (System.currentTimeMillis() - pendingResetTs) <= 5_000L

                val options = manager.getAppWidgetOptions(appWidgetId)
                val minWidth = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
                val compact = minWidth in 1..199

                val views = RemoteViews(context.packageName, R.layout.notekar_sobriety_widget)

                if (!sobrietyEnabled) {
                    views.setTextViewText(R.id.widget_streak_days, "--")
                    views.setTextViewText(R.id.widget_streak_label, "SETUP")
                    views.setViewVisibility(R.id.widget_sobriety_chronometer, View.GONE)

                    if (compact) {
                        views.setViewVisibility(R.id.widget_details_container, View.GONE)
                        views.setViewVisibility(R.id.widget_spacer, View.GONE)
                    } else {
                        views.setViewVisibility(R.id.widget_details_container, View.VISIBLE)
                        views.setViewVisibility(R.id.widget_spacer, View.VISIBLE)
                        views.setTextViewText(R.id.widget_sobriety_header, "SOBRIETY TRACKER")
                        views.setTextViewText(R.id.widget_streak_milestone, "Sobriety mode off")
                        views.setTextViewText(
                            R.id.widget_last_relapse_time,
                            "Tap to set up in NoteKar"
                        )
                    }
                } else {
                    views.setTextViewText(R.id.widget_streak_days, streakDays)
                    views.setTextViewText(R.id.widget_streak_label, "CLEAN")

                    if (sobrietyStartTs > 0L) {
                        val elapsed = (System.currentTimeMillis() - sobrietyStartTs).coerceAtLeast(0L)
                        val base = SystemClock.elapsedRealtime() - elapsed
                        views.setViewVisibility(R.id.widget_sobriety_chronometer, View.VISIBLE)
                        views.setChronometer(R.id.widget_sobriety_chronometer, base, null, true)
                    } else {
                        views.setViewVisibility(R.id.widget_sobriety_chronometer, View.GONE)
                    }

                    if (compact) {
                        views.setViewVisibility(R.id.widget_details_container, View.GONE)
                        views.setViewVisibility(R.id.widget_spacer, View.GONE)
                    } else {
                        views.setViewVisibility(R.id.widget_details_container, View.VISIBLE)
                        views.setViewVisibility(R.id.widget_spacer, View.VISIBLE)
                        views.setTextViewText(R.id.widget_sobriety_header, "SOBRIETY ACTIVE")
                        views.setTextViewText(
                            R.id.widget_streak_milestone,
                            if (streakMilestone.isNotEmpty()) streakMilestone else "Clean Streak"
                        )
                        views.setTextViewText(
                            R.id.widget_last_relapse_time,
                            if (lastRelapseTime.isNotEmpty()) "Last reset: $lastRelapseTime" else "No relapse recorded"
                        )
                    }
                }

                views.setOnClickPendingIntent(
                    R.id.widget_root,
                    launchIntent(
                        context,
                        appWidgetId,
                        "app.notekar.notekar.ACTION_OPEN",
                        "sobriety"
                    )
                )

                if (!sobrietyEnabled) {
                    views.setTextViewText(R.id.widget_single, "SET UP")
                    views.setOnClickPendingIntent(
                        R.id.widget_single,
                        launchIntent(
                            context,
                            appWidgetId + 10,
                            "app.notekar.notekar.ACTION_OPEN",
                            "sobriety"
                        )
                    )
                } else {
                    views.setTextViewText(
                        R.id.widget_single,
                        if (isConfirmPending) "TAP TO CONFIRM" else "RESET STREAK"
                    )
                    views.setOnClickPendingIntent(
                        R.id.widget_single,
                        launchBackgroundLogIntent(
                            context,
                            appWidgetId + 10,
                            "single",
                            "#relapse"
                        )
                    )
                }

                views.setOnClickPendingIntent(
                    R.id.widget_note,
                    launchQuickNoteActivityIntent(context, appWidgetId + 40)
                )

                manager.updateAppWidget(appWidgetId, views)
            } catch (e: Exception) {
                android.util.Log.e("SobrietyWidget", "Failed to update Sobriety widget", e)
            }
        }

        fun updateAllWidgets(context: Context) {
            try {
                val manager = AppWidgetManager.getInstance(context) ?: return
                val ids = manager.getAppWidgetIds(
                    ComponentName(context, SobrietyWidgetProvider::class.java)
                )
                ids.forEach { id ->
                    updateWidget(context, manager, id)
                }
            } catch (e: Exception) {
                android.util.Log.e("SobrietyWidget", "Failed to update all sobriety widgets", e)
            }
        }
    }
}
