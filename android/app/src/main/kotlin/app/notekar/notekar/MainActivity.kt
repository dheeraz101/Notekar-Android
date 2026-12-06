package app.notekar.notekar

import android.Manifest
import android.app.AlarmManager
import android.app.KeyguardManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ClipData
import android.content.ComponentName
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.MediaRecorder
import android.media.RingtoneManager
import android.media.SoundPool
import android.net.Uri
import android.os.BatteryManager
import android.os.Build
import android.os.Environment
import android.os.PowerManager
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.MediaStore
import android.provider.Settings
import androidx.core.app.NotificationCompat
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class MainActivity : FlutterActivity() {
    private var pendingOpenResult: MethodChannel.Result? = null
    private var pendingPrivacyResult: MethodChannel.Result? = null
    private var pendingLaunchAction: String? = null
    private var pendingLaunchPayload: Map<String, Any?>? = null
    private var pendingNotificationResult: MethodChannel.Result? = null
    private var pendingAudioResult: MethodChannel.Result? = null
    private var pendingCameraResult: MethodChannel.Result? = null
    private var soundPool: SoundPool? = null
    private var clickSoundId: Int = 0
    private var shhhSoundId: Int = 0

    private var activeMediaRecorder: MediaRecorder? = null
    private var activeRecordingFile: File? = null
    private var activeRecordingStartTime: Long = 0L
    private var activeMediaPlayer: MediaPlayer? = null
    private var activePlayingPath: String? = null
    private var hapticsChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        try {
            val prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val obfuscate = prefs.getBoolean("flutter.obfuscate_in_recents", false)
            if (obfuscate) {
                window.addFlags(android.view.WindowManager.LayoutParams.FLAG_SECURE)
            }
        } catch (e: Exception) {
            android.util.Log.e("MainActivity", "Failed to apply FLAG_SECURE early in onCreate", e)
        }
        super.onCreate(savedInstanceState)
    }

    override fun onStart() {
        super.onStart()
        FloatingTimerService.setAppInForeground(true)
    }

    override fun onStop() {
        super.onStop()
        FloatingTimerService.setAppInForeground(false)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        pendingLaunchPayload = payloadFromIntent(intent)
        pendingLaunchAction =
            actionFromIntent(intent) ?: pendingLaunchPayload?.get("action") as? String
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingLaunchPayload = payloadFromIntent(intent)
        pendingLaunchAction =
            actionFromIntent(intent) ?: pendingLaunchPayload?.get("action") as? String

        Thread {
            try {
                ReminderReceiver.rescheduleAll(applicationContext)
            } catch (e: Exception) {
                android.util.Log.e("MainActivity", "Failed to reschedule reminders on launch", e)
            }
        }.start()

        Thread {
            try {
                val prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                val showPanel = prefs.getBoolean("flutter.show_persistent_notification", false)
                if (showPanel) {
                    showPersistentControlPanel(applicationContext)
                }
            } catch (e: Exception) {
                android.util.Log.e("MainActivity", "Failed to initialize persistent control panel", e)
            }
        }.start()

        Thread {
            try {
                UnlockReceiver.updateUnlockReceiver(applicationContext)
            } catch (e: Exception) {
                android.util.Log.e("MainActivity", "Failed to initialize UnlockReceiver", e)
            }
        }.start()

        Thread {
            initSoundPool()
        }.start()

        val channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "notekar/files"
        )
        activeChannel = channel
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "saveTextFile" -> {
                    val fileName = call.argument<String>("fileName") ?: "notekar-export.txt"
                    val content = call.argument<String>("content") ?: ""
                    val mimeType = call.argument<String>("mimeType") ?: "text/plain"
                    try {
                        val savedUri = saveTextFile(fileName, content, mimeType)
                        result.success(savedUri)
                    } catch (error: Exception) {
                        result.error("EXPORT_FAILED", error.message, null)
                    }
                }

                "saveImageToGallery" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val fileName = call.argument<String>("fileName") ?: "notekar_notice_${System.currentTimeMillis()}.jpg"
                    val mimeType = call.argument<String>("mimeType") ?: "image/jpeg"
                    if (bytes == null || bytes.isEmpty()) {
                        result.error("INVALID_BYTES", "No image bytes provided", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val savedUri = saveImageToGallery(fileName, bytes, mimeType)
                        result.success(savedUri)
                    } catch (error: Exception) {
                        result.error("SAVE_FAILED", error.message, null)
                    }
                }

                "openTextFile" -> {
                    if (pendingOpenResult != null) {
                        try {
                            pendingOpenResult?.error(
                                "OPEN_CANCELLED",
                                "New file picker request received",
                                null
                            )
                        } catch (_: Exception) {
                        }
                        pendingOpenResult = null
                    }
                    pendingOpenResult = result
                    val mimeType = call.argument<String>("mimeType") ?: "application/json"
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = mimeType
                    }
                    try {
                        startActivityForResult(intent, OPEN_TEXT_FILE_REQUEST)
                    } catch (error: Exception) {
                        pendingOpenResult = null
                        result.error("OPEN_FAILED", error.message, null)
                    }
                }

                "appDataDir" -> result.success(applicationContext.filesDir.absolutePath)

                "checkAudioPermission" -> {
                    val granted = checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
                    result.success(granted)
                }

                "requestAudioPermission" -> {
                    if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
                        result.success(true)
                        return@setMethodCallHandler
                    }
                    if (pendingAudioResult != null) {
                        result.error("PERMISSION_BUSY", "An audio permission request is already pending", null)
                        return@setMethodCallHandler
                    }
                    pendingAudioResult = result
                    requestPermissions(
                        arrayOf(Manifest.permission.RECORD_AUDIO),
                        AUDIO_PERMISSION_REQUEST
                    )
                }

                "checkCameraPermission" -> {
                    val granted = checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED
                    result.success(granted)
                }

                "requestCameraPermission" -> {
                    if (checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) {
                        result.success(true)
                        return@setMethodCallHandler
                    }
                    if (pendingCameraResult != null) {
                        result.error("PERMISSION_BUSY", "A camera permission request is already pending", null)
                        return@setMethodCallHandler
                    }
                    pendingCameraResult = result
                    requestPermissions(
                        arrayOf(Manifest.permission.CAMERA),
                        CAMERA_PERMISSION_REQUEST
                    )
                }

                "openAppSettings" -> {
                    try {
                        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                            data = Uri.parse("package:$packageName")
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("APP_SETTINGS_FAILED", e.message, null)
                    }
                }

                "startAudioRecording" -> {
                    try {
                        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
                            result.error("PERMISSION_DENIED", "RECORD_AUDIO permission not granted", null)
                            return@setMethodCallHandler
                        }
                        activeMediaRecorder?.apply {
                            try { stop() } catch (_: Exception) {}
                            release()
                        }
                        val mediaDir = File(applicationContext.filesDir, "notekar_media/voice")
                        if (!mediaDir.exists()) mediaDir.mkdirs()
                        val file = File(mediaDir, "voice_${System.currentTimeMillis()}_${(1000..9999).random()}.m4a")
                        val recorder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            MediaRecorder(applicationContext)
                        } else {
                            @Suppress("DEPRECATION")
                            MediaRecorder()
                        }
                        recorder.setAudioSource(MediaRecorder.AudioSource.MIC)
                        recorder.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
                        recorder.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
                        recorder.setAudioEncodingBitRate(128000)
                        recorder.setAudioSamplingRate(44100)
                        recorder.setOutputFile(file.absolutePath)
                        recorder.prepare()
                        recorder.start()
                        activeMediaRecorder = recorder
                        activeRecordingFile = file
                        activeRecordingStartTime = System.currentTimeMillis()
                        result.success(mapOf(
                            "filePath" to "voice/${file.name}",
                            "absolutePath" to file.absolutePath
                        ))
                    } catch (e: Exception) {
                        result.error("RECORDING_START_FAILED", e.message, null)
                    }
                }

                "stopAudioRecording" -> {
                    try {
                        val recorder = activeMediaRecorder
                        val file = activeRecordingFile
                        val durationMs = (System.currentTimeMillis() - activeRecordingStartTime).coerceAtLeast(0L)
                        if (recorder != null) {
                            try {
                                recorder.stop()
                            } catch (_: Exception) {}
                            recorder.release()
                            activeMediaRecorder = null
                        }
                        activeRecordingFile = null
                        if (file != null && file.exists()) {
                            if (file.length() < 256 || durationMs < 400) {
                                try { file.delete() } catch (_: Exception) {}
                                result.error("RECORDING_TOO_SHORT", "Recording was too short to capture audio", null)
                            } else {
                                result.success(mapOf(
                                    "filePath" to "voice/${file.name}",
                                    "absolutePath" to file.absolutePath,
                                    "durationMs" to durationMs
                                ))
                            }
                        } else {
                            result.error("RECORDING_FAILED", "Recorded file not found", null)
                        }
                    } catch (e: Exception) {
                        result.error("RECORDING_STOP_FAILED", e.message, null)
                    }
                }

                "cancelAudioRecording" -> {
                    try {
                        activeMediaRecorder?.apply {
                            try { stop() } catch (_: Exception) {}
                            release()
                        }
                        activeMediaRecorder = null
                        activeRecordingFile?.delete()
                        activeRecordingFile = null
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }

                "getRecordingAmplitude" -> {
                    try {
                        val amp = activeMediaRecorder?.maxAmplitude ?: 0
                        result.success(amp)
                    } catch (e: Exception) {
                        result.success(0)
                    }
                }

                "playAudio" -> {
                    try {
                        val pathArg = call.argument<String>("path") ?: ""
                        val speedArg = call.argument<Double>("speed") ?: 1.0
                        val resolvedFile = if (File(pathArg).isAbsolute) {
                            File(pathArg)
                        } else {
                            val clean = pathArg.removePrefix("notekar_media/").removePrefix("/")
                            File(applicationContext.filesDir, "notekar_media/$clean")
                        }
                        if (!resolvedFile.exists()) {
                            result.error("FILE_NOT_FOUND", "Audio file not found at: ${resolvedFile.path}", null)
                            return@setMethodCallHandler
                        }
                        activeMediaPlayer?.apply {
                            try { stop() } catch (_: Exception) {}
                            release()
                        }
                        val player = MediaPlayer()
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                            player.setAudioAttributes(
                                AudioAttributes.Builder()
                                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                                    .setUsage(AudioAttributes.USAGE_MEDIA)
                                    .build()
                            )
                        }
                        player.setDataSource(resolvedFile.absolutePath)
                        player.prepare()
                        player.setVolume(1.0f, 1.0f)
                        player.setOnCompletionListener {
                            try {
                                it.seekTo(0)
                            } catch (_: Exception) {}
                            try {
                                runOnUiThread {
                                    activeChannel?.invokeMethod("onPlaybackComplete", mapOf("path" to pathArg))
                                }
                            } catch (_: Exception) {}
                        }
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            try {
                                player.playbackParams = player.playbackParams.setSpeed(speedArg.toFloat())
                            } catch (_: Exception) {}
                        }
                        player.start()
                        activeMediaPlayer = player
                        activePlayingPath = pathArg
                        result.success(mapOf(
                            "durationMs" to player.duration,
                            "positionMs" to player.currentPosition
                        ))
                    } catch (e: Exception) {
                        result.error("PLAYBACK_FAILED", e.message, null)
                    }
                }

                "pauseAudio" -> {
                    try {
                        activeMediaPlayer?.let {
                            if (it.isPlaying) it.pause()
                        }
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }

                "resumeAudio" -> {
                    try {
                        activeMediaPlayer?.start()
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }

                "stopAudio" -> {
                    try {
                        activeMediaPlayer?.apply {
                            try { stop() } catch (_: Exception) {}
                            release()
                        }
                        activeMediaPlayer = null
                        activePlayingPath = null
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }

                "seekAudio" -> {
                    try {
                        val positionMs = call.argument<Int>("positionMs") ?: 0
                        activeMediaPlayer?.seekTo(positionMs)
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }

                "setAudioSpeed" -> {
                    try {
                        val speedArg = call.argument<Double>("speed") ?: 1.0
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            activeMediaPlayer?.let { player ->
                                val wasPlaying = try { player.isPlaying } catch (_: Exception) { false }
                                player.playbackParams = player.playbackParams.setSpeed(speedArg.toFloat())
                                if (!wasPlaying) {
                                    try { player.pause() } catch (_: Exception) {}
                                }
                            }
                        }
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }

                "getAudioPlaybackState" -> {
                    try {
                        val player = activeMediaPlayer
                        if (player != null) {
                            var isPlaying = false
                            var pos = 0
                            var dur = 0
                            try {
                                isPlaying = player.isPlaying
                                pos = player.currentPosition
                                dur = player.duration
                            } catch (_: Exception) {}
                            result.success(mapOf(
                                "isPlaying" to isPlaying,
                                "positionMs" to pos,
                                "durationMs" to dur,
                                "path" to (activePlayingPath ?: "")
                            ))
                        } else {
                            result.success(mapOf(
                                "isPlaying" to false,
                                "positionMs" to 0,
                                "durationMs" to 0,
                                "path" to ""
                            ))
                        }
                    } catch (e: Exception) {
                        result.success(mapOf("isPlaying" to false, "positionMs" to 0, "durationMs" to 0, "path" to ""))
                    }
                }

                "canUsePrivacyLock" -> result.success(canUsePrivacyLock())
                "authenticatePrivacyLock" -> {
                    if (pendingPrivacyResult != null) {
                        try {
                            pendingPrivacyResult?.error(
                                "AUTH_CANCELLED",
                                "New auth request received",
                                null
                            )
                        } catch (_: Exception) {
                        }
                        pendingPrivacyResult = null
                    }
                    authenticatePrivacyLock(result)
                }

                "isDeviceLocked" -> {
                    val keyguardManager =
                        getSystemService(Context.KEYGUARD_SERVICE) as? KeyguardManager
                    result.success(keyguardManager?.isKeyguardLocked ?: false)
                }

                "closeLockscreenActivity" -> {
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                            finishAndRemoveTask()
                        } else {
                            finish()
                        }
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }

                "getLaunchAction" -> {
                    val act =
                        pendingLaunchAction ?: (pendingLaunchPayload?.get("action") as? String)
                    result.success(act)
                    pendingLaunchAction = null
                    pendingLaunchPayload = null
                }

                "getLaunchPayload" -> {
                    val payload = pendingLaunchPayload ?: if (pendingLaunchAction != null) {
                        mapOf("action" to pendingLaunchAction)
                    } else {
                        null
                    }
                    result.success(payload)
                    pendingLaunchPayload = null
                    pendingLaunchAction = null
                }

                "updateWidgetState" -> {
                    try {
                        val todayCount = call.argument<Int>("todayCount") ?: 0
                        val mode = call.argument<String>("mode") ?: "two-way"
                        val nextAction = call.argument<String>("nextAction") ?: "in"
                        val lastType = call.argument<String>("lastType") ?: ""
                        val lastTimestamp = call.argument<Number>("lastTimestamp")?.toLong() ?: 0L
                        val hasMoments = call.argument<Boolean>("hasMoments") ?: false
                        val historyList = call.argument<List<String>>("historyList") ?: emptyList()
                        val historyString = historyList.joinToString("\n")

                        val sobrietyEnabled = call.argument<Boolean>("sobrietyEnabled") ?: false
                        val streakDays = call.argument<String>("streakDays") ?: "0h"
                        val streakMilestone = call.argument<String>("streakMilestone") ?: ""
                        val lastRelapseTime = call.argument<String>("lastRelapseTime") ?: ""
                        val sobrietyStartTimestamp =
                            call.argument<Number>("sobrietyStartTimestamp")?.toLong() ?: 0L
                        val lastPhotoPath = call.argument<String>("lastPhotoPath") ?: ""
                        val activeCategory = call.argument<String>("activeCategory") ?: "All"
                        val isPaused = call.argument<Boolean>("isPaused") ?: false
                        val pausedAt = call.argument<Number>("pausedAt")?.toLong() ?: 0L
                        val focusRatio = call.argument<Int>("focusRatio") ?: 0
                        val totalTracked = call.argument<String>("totalTracked") ?: "0m"
                        val totalWasted = call.argument<String>("totalWasted") ?: "0m"
                        val categoriesList = call.argument<List<String>>("categories") ?: emptyList()
                        val categoriesJson = org.json.JSONArray(categoriesList).toString()

                        val prefs = getSharedPreferences(
                            NoteKarWidgetProvider.PREFS_NAME,
                            Context.MODE_PRIVATE
                        )

                        prefs.edit()
                            .putInt(NoteKarWidgetProvider.KEY_TODAY_COUNT, todayCount)
                            .putString(NoteKarWidgetProvider.KEY_MODE, mode)
                            .putString(NoteKarWidgetProvider.KEY_NEXT_ACTION, nextAction)
                            .putString(NoteKarWidgetProvider.KEY_LAST_TYPE, lastType)
                            .putLong(NoteKarWidgetProvider.KEY_LAST_TIMESTAMP, lastTimestamp)
                            .putBoolean(NoteKarWidgetProvider.KEY_HAS_MOMENTS, hasMoments)
                            .putString(NoteKarWidgetProvider.KEY_HISTORY, historyString)
                            .putBoolean(NoteKarWidgetProvider.KEY_SOBRIETY_ENABLED, sobrietyEnabled)
                            .putString(NoteKarWidgetProvider.KEY_STREAK_DAYS, streakDays)
                            .putString(NoteKarWidgetProvider.KEY_STREAK_MILESTONE, streakMilestone)
                            .putString(NoteKarWidgetProvider.KEY_LAST_RELAPSE_TIME, lastRelapseTime)
                            .putLong(NoteKarWidgetProvider.KEY_SOBRIETY_START_TS, sobrietyStartTimestamp)
                            .putString(NoteKarWidgetProvider.KEY_LAST_PHOTO_PATH, lastPhotoPath)
                            .putString(NoteKarWidgetProvider.KEY_ACTIVE_CATEGORY, activeCategory)
                            .putBoolean(NoteKarWidgetProvider.KEY_IS_PAUSED, isPaused)
                            .putLong(NoteKarWidgetProvider.KEY_PAUSED_AT, pausedAt)
                            .putInt(NoteKarWidgetProvider.KEY_FOCUS_RATIO, focusRatio)
                            .putString(NoteKarWidgetProvider.KEY_TOTAL_TRACKED, totalTracked)
                            .putString(NoteKarWidgetProvider.KEY_TOTAL_WASTED, totalWasted)
                            .putString(NoteKarWidgetProvider.KEY_AVAILABLE_CATEGORIES, categoriesJson)
                            .apply()

                        NoteKarWidgetProvider.updateAllWidgets(this)
                        FloatingTimerService.updateState(this)

                        val fp =
                            getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                        if (fp.getBoolean("flutter.show_persistent_notification", false)) {
                            showPersistentControlPanel(this)
                        }

                        result.success(null)
                    } catch (e: Exception) {
                        result.error("WIDGET_UPDATE_FAILED", e.message, null)
                    }
                }

                "launchCaptureAlive" -> {
                    try {
                        val goalId = call.argument<String>("goalId")
                        val category = call.argument<String>("category")
                        val intent = Intent(this, CaptureAliveActivity::class.java).apply {
                            if (!goalId.isNullOrBlank()) {
                                putExtra(CaptureAliveActivity.EXTRA_GOAL_ID, goalId)
                            }
                            if (!category.isNullOrBlank()) {
                                putExtra(CaptureAliveActivity.EXTRA_CATEGORY, category)
                            }
                        }
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("CAPTURE_ALIVE_FAILED", e.message, null)
                    }
                }

                "setAppIconStyle" -> {
                    val style = call.argument<String>("style") ?: "default"
                    try {
                        setAppIconStyle(style)
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("ICON_STYLE_FAILED", error.message, null)
                    }
                }

                "openUrl" -> {
                    val url = call.argument<String>("url") ?: ""
                    try {
                        openUrl(url)
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("OPEN_URL_FAILED", error.message, null)
                    }
                }

                "showUpdateNotification" -> {
                    val title = call.argument<String>("title") ?: "NoteKar update available"
                    val body = call.argument<String>("body") ?: "Tap to open the latest release."
                    val url = call.argument<String>("url")
                        ?: "https://github.com/dheeraz101/Notekar-Android/releases"
                    try {
                        showUpdateNotification(title, body, url)
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("NOTIFICATION_FAILED", error.message, null)
                    }
                }

                "canPostNotifications" -> {
                    result.success(canPostNotifications())
                }

                "requestNotificationPermission" -> {
                    if (pendingNotificationResult != null) {
                        try {
                            pendingNotificationResult?.error(
                                "PERMISSION_CANCELLED",
                                "New permission request received",
                                null
                            )
                        } catch (_: Exception) {
                        }
                        pendingNotificationResult = null
                    }
                    requestNotificationPermission(result)
                }

                "canScheduleExactAlarms" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
                        result.success(alarmManager.canScheduleExactAlarms())
                    } else {
                        result.success(true)
                    }
                }

                "requestExactAlarmPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        try {
                            val intent = Intent().apply {
                                action =
                                    android.provider.Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM
                                data = Uri.parse("package:${packageName}")
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            try {
                                val intent =
                                    Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                        data = Uri.parse("package:${packageName}")
                                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                    }
                                startActivity(intent)
                                result.success(true)
                            } catch (_: Exception) {
                                result.success(false)
                            }
                        }
                    } else {
                        result.success(true)
                    }
                }

                "isIgnoringBatteryOptimizations" -> {
                    val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                    result.success(pm.isIgnoringBatteryOptimizations(packageName))
                }

                "isPowerSaveMode" -> {
                    val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager
                    result.success(pm?.isPowerSaveMode ?: false)
                }

                "getBatteryLevel" -> {
                    val batteryIntent = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
                    val level = batteryIntent?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
                    val scale = batteryIntent?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
                    if (level >= 0 && scale > 0) {
                        result.success((level * 100) / scale)
                    } else {
                        result.success(100)
                    }
                }

                "isPluggedIn" -> {
                    val batteryIntent = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
                    val plugged = batteryIntent?.getIntExtra(BatteryManager.EXTRA_PLUGGED, 0) ?: 0
                    result.success(plugged != 0)
                }

                "requestIgnoreBatteryOptimizations" -> {
                    try {
                        val intent =
                            Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                                data = Uri.parse("package:${packageName}")
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        try {
                            val intent =
                                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                    data = Uri.parse("package:${packageName}")
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                            startActivity(intent)
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                }

                "openAutoStartSettings" -> {
                    result.success(openAutoStartSettings())
                }

                "appCacheDir" -> {
                    result.success(
                        applicationContext.externalCacheDir?.absolutePath
                            ?: applicationContext.cacheDir.absolutePath
                    )
                }

                "shareText" -> {
                    val text = call.argument<String>("text") ?: ""
                    val titleText = call.argument<String>("title") ?: "Share Milestone"
                    try {
                        val sendIntent = Intent().apply {
                            action = Intent.ACTION_SEND
                            putExtra(Intent.EXTRA_TEXT, text)
                            type = "text/plain"
                        }
                        val shareIntent = Intent.createChooser(sendIntent, titleText).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(shareIntent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("SHARE_FAILED", e.message, null)
                    }
                }

                "shareImageBytes" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val fileName = call.argument<String>("fileName") ?: "milestone-card.png"
                    val titleText = call.argument<String>("title") ?: "Share Milestone Peak"
                    val text = call.argument<String>("text") ?: ""
                    if (bytes != null) {
                        try {
                            val cacheFolder =
                                File(applicationContext.cacheDir, "milestones").apply { mkdirs() }
                            val imageFile = File(cacheFolder, fileName)
                            imageFile.writeBytes(bytes)
                            val imageUri = FileProvider.getUriForFile(
                                applicationContext,
                                "${packageName}.fileprovider",
                                imageFile
                            )
                            val sendIntent = Intent(Intent.ACTION_SEND).apply {
                                type = "image/png"
                                putExtra(Intent.EXTRA_STREAM, imageUri)
                                if (text.isNotBlank()) {
                                    putExtra(Intent.EXTRA_TEXT, text)
                                }
                                clipData = ClipData.newRawUri("Milestone Card", imageUri)
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            }
                            val shareIntent = Intent.createChooser(sendIntent, titleText).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            }
                            startActivity(shareIntent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SHARE_IMAGE_FAILED", e.message, null)
                        }
                    } else {
                        result.error("INVALID_ARGS", "Image bytes are missing", null)
                    }
                }

                "canInstallPackages" -> {
                    result.success(canInstallPackages())
                }

                "openInstallPermissionSettings" -> {
                    result.success(openInstallPermissionSettings())
                }

                "installApk" -> {
                    val filePath = call.argument<String>("filePath") ?: ""
                    result.success(installApk(filePath))
                }

                "getFileSha256" -> {
                    val filePath = call.argument<String>("filePath") ?: ""
                    result.success(getFileSha256(filePath))
                }

                "setObfuscateInRecents", "setWindowObfuscation" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    try {
                        if (enabled) {
                            window.addFlags(android.view.WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(android.view.WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("FLAG_SECURE_FAILED", e.message, null)
                    }
                }

                "setPersistentControlPanel" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    try {
                        if (enabled) {
                            showPersistentControlPanel(this)
                        } else {
                            cancelPersistentControlPanel(this)
                        }
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("PANEL_FAILED", e.message, null)
                    }
                }

                "configureRemoteNotices" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    val feedUrl = call.argument<String>("feedUrl") ?: ""
                    val checkOnlyOnOpen = call.argument<Boolean>("checkOnlyOnOpen") ?: false
                    RemoteNoticeReceiver.configure(
                        applicationContext,
                        enabled,
                        feedUrl,
                        checkOnlyOnOpen
                    )
                    result.success(null)
                }

                "checkRemoteNoticesNow" -> {
                    RemoteNoticeReceiver.checkNow(applicationContext)
                    result.success(null)
                }

                "playReflectionSound" -> {
                    try {
                        val soundUri =
                            RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                                ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                        val ringtone = RingtoneManager.getRingtone(applicationContext, soundUri)
                        ringtone?.play()
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }

                "scheduleReminder" -> {
                    val id = call.argument<String>("id") ?: ""
                    val type = call.argument<String>("type") ?: "daily"
                    val hour = call.argument<Int>("hour") ?: 0
                    val minute = call.argument<Int>("minute") ?: 0
                    val daysOfWeek = call.argument<List<Int>>("daysOfWeek")
                    val dayOfMonth = call.argument<Int>("dayOfMonth")
                    val intervalMinutes = call.argument<Int>("intervalMinutes")
                    val delaySeconds = call.argument<Int>("delaySeconds")
                    val startHour = call.argument<Int>("startHour")
                    val startMinute = call.argument<Int>("startMinute")
                    val endHour = call.argument<Int>("endHour")
                    val endMinute = call.argument<Int>("endMinute")
                    val title = call.argument<String>("title") ?: "NoteKar Reminder"
                    val body = call.argument<String>("body") ?: "Time to log a moment!"
                    if (id.isNotBlank()) {
                        ReminderReceiver.schedule(
                            applicationContext,
                            id,
                            type,
                            hour,
                            minute,
                            daysOfWeek,
                            dayOfMonth,
                            intervalMinutes,
                            delaySeconds,
                            startHour,
                            startMinute,
                            endHour,
                            endMinute,
                            title,
                            body
                        )
                    }
                    result.success(null)
                }

                "cancelReminder" -> {
                    val id = call.argument<String>("id") ?: ""
                    if (id.isNotBlank()) {
                        ReminderReceiver.cancel(applicationContext, id)
                    }
                    result.success(null)
                }

                "playAcousticSound" -> {
                    try {
                        if (soundPool == null || clickSoundId == 0) {
                            initSoundPool()
                        }
                        if (soundPool != null && clickSoundId != 0) {
                            soundPool?.play(clickSoundId, 1.0f, 1.0f, 1, 0, 1.0f)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }

                "playShhhSound", "playSwipeSound" -> {
                    try {
                        if (soundPool == null || shhhSoundId == 0) {
                            initSoundPool()
                        }
                        if (soundPool != null && shhhSoundId != 0) {
                            soundPool?.play(shhhSoundId, 0.9f, 0.9f, 1, 0, 1.0f)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }

                "hasUsagePermission" -> {
                    result.success(DigitalWellbeingManager.hasUsagePermission(applicationContext))
                }

                "openUsageAccessSettings" -> {
                    DigitalWellbeingManager.openUsageAccessSettings(this)
                    result.success(true)
                }

                "getDailyUsageStats" -> {
                    val startMs = call.argument<Number>("startTimeMs")?.toLong()
                    val endMs = call.argument<Number>("endTimeMs")?.toLong()
                    Thread {
                        try {
                            val stats = DigitalWellbeingManager.getDailyUsageStats(
                                applicationContext,
                                startMs,
                                endMs
                            )
                            runOnUiThread {
                                if (!isDestroyed && !isFinishing) {
                                    try {
                                        result.success(stats)
                                    } catch (_: IllegalStateException) {}
                                }
                            }
                        } catch (e: Exception) {
                            runOnUiThread {
                                if (!isDestroyed && !isFinishing) {
                                    try {
                                        result.error("USAGE_STATS_ERROR", e.message, null)
                                    } catch (_: IllegalStateException) {}
                                }
                            }
                        }
                    }.start()
                }

                "canDrawOverlays" -> {
                    val canDraw = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        Settings.canDrawOverlays(this)
                    } else {
                        true
                    }
                    result.success(canDraw)
                }

                "requestOverlayPermission" -> {
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            val intent = Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName")
                            )
                            startActivity(intent)
                        }
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("OVERLAY_PERMISSION_ERROR", e.message, null)
                    }
                }

                "startFloatingTimer" -> {
                    FloatingTimerService.start(this)
                    result.success(true)
                }

                "stopFloatingTimer" -> {
                    FloatingTimerService.stop(this)
                    result.success(true)
                }

                "updateLogAfterUnlock" -> {
                    try {
                        val enabled = call.argument<Boolean>("enabled")
                        if (enabled != null) {
                            val flutterPrefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                            flutterPrefs.edit().putBoolean("flutter.m-log-after-unlock", enabled).apply()
                        }
                        UnlockReceiver.updateUnlockReceiver(applicationContext)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("UNLOCK_RECEIVER_ERROR", e.message, null)
                    }
                }

                else -> result.notImplemented()
            }
        }

        val haptics = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.notekar.notekar/haptics"
        )
        hapticsChannel = haptics
        haptics.setMethodCallHandler { call, result ->
            when (call.method) {
                "light", "selection", "success", "sessionStart", "sessionEnd", "warning" -> {
                    performNativeHaptic(call.method)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.notekar.notekar/sound"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "sessionStart", "sessionEnd", "tapLight", "tapConfirm",
                "habitCheck", "milestone", "destructive", "error" -> {
                    playNativeSound(call.method)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun playNativeSound(type: String) {
        try {
            val audioManager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager
            if (audioManager != null && audioManager.ringerMode == AudioManager.RINGER_MODE_SILENT) {
                return
            }
            if (soundPool == null || (clickSoundId == 0 && shhhSoundId == 0)) {
                initSoundPool()
            }
            val sp = soundPool ?: return
            when (type) {
                "destructive" -> if (shhhSoundId != 0) sp.play(shhhSoundId, 0.9f, 0.9f, 1, 0, 1.0f)
                "sessionStart" -> if (clickSoundId != 0) sp.play(clickSoundId, 1.0f, 1.0f, 1, 0, 1.05f)
                "sessionEnd" -> if (clickSoundId != 0) sp.play(clickSoundId, 0.9f, 0.9f, 1, 0, 0.95f)
                "tapLight" -> if (clickSoundId != 0) sp.play(clickSoundId, 0.6f, 0.6f, 1, 0, 1.05f)
                "tapConfirm" -> if (clickSoundId != 0) sp.play(clickSoundId, 0.85f, 0.85f, 1, 0, 1.0f)
                "habitCheck" -> if (clickSoundId != 0) sp.play(clickSoundId, 1.0f, 1.0f, 1, 0, 1.1f)
                "milestone" -> if (clickSoundId != 0) sp.play(clickSoundId, 1.0f, 1.0f, 1, 0, 1.15f)
                "error" -> if (clickSoundId != 0) sp.play(clickSoundId, 0.9f, 0.9f, 1, 0, 0.8f)
            }
        } catch (e: Exception) {
            android.util.Log.e("MainActivity", "Failed to play native sound", e)
        }
    }

    private fun getVibrator(): Vibrator? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager
            manager?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
    }

    private fun performNativeHaptic(type: String) {
        try {
            val vibrator = getVibrator() ?: return
            if (!vibrator.hasVibrator()) return

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                val composition = buildHapticComposition(vibrator, type)
                if (composition != null) {
                    vibrator.vibrate(composition)
                    return
                }
            }

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val effectId = when (type) {
                    "light", "selection" -> VibrationEffect.EFFECT_TICK
                    "success", "sessionEnd" -> VibrationEffect.EFFECT_CLICK
                    "sessionStart" -> VibrationEffect.EFFECT_HEAVY_CLICK
                    "warning" -> VibrationEffect.EFFECT_DOUBLE_CLICK
                    else -> VibrationEffect.EFFECT_TICK
                }
                vibrator.vibrate(VibrationEffect.createPredefined(effectId))
                return
            }

            val durationMs = when (type) {
                "selection" -> 10L
                "light" -> 12L
                "sessionEnd" -> 20L
                "success" -> 24L
                "sessionStart" -> 30L
                "warning" -> 45L
                else -> 12L
            }
            @Suppress("DEPRECATION")
            vibrator.vibrate(durationMs)
        } catch (e: Exception) {
            android.util.Log.e("MainActivity", "Failed to perform native haptic: $type", e)
        }
    }

    @androidx.annotation.RequiresApi(Build.VERSION_CODES.R)
    private fun buildHapticComposition(vibrator: Vibrator, type: String): VibrationEffect? {
        val requiredPrimitives = when (type) {
            "light", "selection" -> intArrayOf(VibrationEffect.Composition.PRIMITIVE_TICK)
            "success", "sessionEnd" -> intArrayOf(
                VibrationEffect.Composition.PRIMITIVE_CLICK,
                VibrationEffect.Composition.PRIMITIVE_TICK
            )
            "sessionStart", "warning" -> intArrayOf(VibrationEffect.Composition.PRIMITIVE_CLICK)
            else -> intArrayOf(VibrationEffect.Composition.PRIMITIVE_TICK)
        }
        @Suppress("SpreadOperator")
        @android.annotation.SuppressLint("WrongConstant")
        val supported = vibrator.areAllPrimitivesSupported(*requiredPrimitives)
        if (!supported) {
            return null
        }

        val composition = VibrationEffect.startComposition()
        when (type) {
            "light" -> composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, 0.5f)
            "selection" -> composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, 0.7f)
            "success" -> {
                composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_CLICK, 0.8f)
                composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, 0.6f, 45)
            }
            "sessionStart" -> {
                composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_CLICK, 0.9f)
                composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_CLICK, 0.6f, 55)
            }
            "sessionEnd" -> {
                composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, 0.7f)
                composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_CLICK, 0.5f, 50)
            }
            "warning" -> {
                composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_CLICK, 1.0f)
                composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_CLICK, 1.0f, 70)
            }
            else -> composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, 0.5f)
        }
        return composition.compose()
    }

    @Synchronized
    private fun initSoundPool() {
        if (soundPool != null) return
        try {
            val audioAttributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            val sp = SoundPool.Builder()
                .setMaxStreams(6)
                .setAudioAttributes(audioAttributes)
                .build()
            val soundResId = resources.getIdentifier("sound_click", "raw", packageName)
            if (soundResId != 0) {
                clickSoundId = sp.load(this, soundResId, 1)
            }
            val shhhResId = resources.getIdentifier("sound_shhh", "raw", packageName)
            if (shhhResId != 0) {
                shhhSoundId = sp.load(this, shhhResId, 1)
            }
            soundPool = sp
        } catch (e: Exception) {
            android.util.Log.e("MainActivity", "Failed to initialize SoundPool", e)
        }
    }

    override fun onDestroy() {
        try {
            soundPool?.release()
            soundPool = null
        } catch (_: Exception) {
        }
        try {
            activeMediaRecorder?.apply {
                try { stop() } catch (_: Exception) {}
                release()
            }
            activeMediaRecorder = null
        } catch (_: Exception) {
        }
        try {
            activeMediaPlayer?.apply {
                try { stop() } catch (_: Exception) {}
                release()
            }
            activeMediaPlayer = null
        } catch (_: Exception) {
        }
        super.onDestroy()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        activeChannel?.setMethodCallHandler(null)
        activeChannel = null
        hapticsChannel?.setMethodCallHandler(null)
        hapticsChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(
            requestCode,
            permissions,
            grantResults
        )

        if (requestCode == AUDIO_PERMISSION_REQUEST) {
            val result = pendingAudioResult
            pendingAudioResult = null

            val granted =
                grantResults.isNotEmpty() &&
                        grantResults[0] == PackageManager.PERMISSION_GRANTED

            result?.success(granted)
            return
        }

        if (requestCode == CAMERA_PERMISSION_REQUEST) {
            val result = pendingCameraResult
            pendingCameraResult = null

            val granted =
                grantResults.isNotEmpty() &&
                        grantResults[0] == PackageManager.PERMISSION_GRANTED

            result?.success(granted)
            return
        }

        if (requestCode != NOTIFICATION_PERMISSION_REQUEST) return

        val result = pendingNotificationResult
        pendingNotificationResult = null

        val granted =
            grantResults.isNotEmpty() &&
                    grantResults[0] == PackageManager.PERMISSION_GRANTED

        result?.success(granted)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == OPEN_TEXT_FILE_REQUEST) {
            val result = pendingOpenResult
            pendingOpenResult = null
            if (result == null) return
            if (resultCode != RESULT_OK || data?.data == null) {
                result.success(null)
                return
            }
            try {
                val text =
                    applicationContext.contentResolver.openInputStream(data.data!!)?.use { stream ->
                        stream.bufferedReader(Charsets.UTF_8).readText()
                    }
                result.success(text)
            } catch (error: Exception) {
                result.error("READ_FAILED", error.message, null)
            }
            return
        }
        if (requestCode == PRIVACY_LOCK_REQUEST) {
            val result = pendingPrivacyResult
            pendingPrivacyResult = null
            result?.success(resultCode == RESULT_OK)
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    private fun saveTextFile(fileName: String, content: String, mimeType: String): String {
        val resolver = applicationContext.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
            put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
        }

        val collection = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            MediaStore.Downloads.EXTERNAL_CONTENT_URI
        } else {
            MediaStore.Files.getContentUri("external")
        }

        val uri = resolver.insert(collection, values)
            ?: throw IllegalStateException("Could not create export file")

        resolver.openOutputStream(uri)?.use { stream ->
            stream.write(content.toByteArray(Charsets.UTF_8))
        } ?: throw IllegalStateException("Could not open export file")

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            values.clear()
            values.put(MediaStore.MediaColumns.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
        }

        return uri.toString()
    }

    private fun saveImageToGallery(fileName: String, bytes: ByteArray, mimeType: String): String {
        val resolver = applicationContext.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, fileName)
            put(MediaStore.Images.Media.MIME_TYPE, mimeType)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/NoteKar")
                put(MediaStore.Images.Media.IS_PENDING, 1)
            }
        }

        val collection = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        } else {
            MediaStore.Images.Media.EXTERNAL_CONTENT_URI
        }

        val uri = resolver.insert(collection, values)
            ?: throw IllegalStateException("Could not create gallery image entry")

        resolver.openOutputStream(uri)?.use { stream ->
            stream.write(bytes)
        } ?: throw IllegalStateException("Could not open gallery image output stream")

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            values.clear()
            values.put(MediaStore.Images.Media.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
        }

        return uri.toString()
    }

    private fun openUrl(url: String) {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        startActivity(intent)
    }

    private fun copySharedStreamToCache(uri: Uri, index: Int): String? {
        return try {
            val cacheFolder = File(cacheDir, "shared_imports").apply { if (!exists()) mkdirs() }
            val mimeType = contentResolver.getType(uri) ?: "image/jpeg"
            val ext = if (mimeType.contains("png")) "png" else if (mimeType.contains("webp")) "webp" else "jpg"
            val targetFile = File(cacheFolder, "share_${System.currentTimeMillis()}_$index.$ext")
            contentResolver.openInputStream(uri)?.use { input ->
                targetFile.outputStream().use { output ->
                    input.copyTo(output)
                }
            }
            if (targetFile.exists() && targetFile.length() > 0) targetFile.absolutePath else null
        } catch (e: Exception) {
            android.util.Log.e("MainActivity", "Failed to copy shared stream uri: $uri", e)
            null
        }
    }

    private fun payloadFromIntent(intent: Intent?): Map<String, Any?>? {
        if (intent == null) return null

        if (intent.getStringExtra("action") == "checkpoint" || intent.getStringExtra("route") == "checkpoint" || intent.getStringExtra(EXTRA_LAUNCH_ACTION) == "checkpoint") {
            return mapOf("action" to "checkpoint")
        }

        if (intent.getStringExtra("action") == "session" || intent.getStringExtra("route") == "session" || intent.getStringExtra(EXTRA_LAUNCH_ACTION) == "session") {
            return mapOf("action" to "session")
        }

        // 1. Check for Share Sheet image streams (ACTION_SEND or ACTION_SEND_MULTIPLE)
        if (intent.action == Intent.ACTION_SEND && intent.type?.startsWith("image/") == true) {
            val imageUri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
            } else {
                @Suppress("DEPRECATION")
                intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)
            }
            if (imageUri != null) {
                val savedPath = copySharedStreamToCache(imageUri, 0)
                if (savedPath != null) {
                    val caption = intent.getStringExtra(Intent.EXTRA_TEXT)
                        ?: intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()
                        ?: intent.getStringExtra(Intent.EXTRA_SUBJECT)
                        ?: ""
                    return mapOf(
                        "action" to "share",
                        "images" to listOf(savedPath),
                        "imagePath" to savedPath,
                        "note" to caption.trim(),
                        "type" to "single"
                    )
                }
            }
        }

        if (intent.action == Intent.ACTION_SEND_MULTIPLE && intent.type?.startsWith("image/") == true) {
            val uris = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM, Uri::class.java)
            } else {
                @Suppress("DEPRECATION")
                intent.getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM)
            }
            if (!uris.isNullOrEmpty()) {
                val savedPaths = mutableListOf<String>()
                for ((idx, u) in uris.take(5).withIndex()) {
                    val saved = copySharedStreamToCache(u, idx)
                    if (saved != null) {
                        savedPaths.add(saved)
                    }
                }
                if (savedPaths.isNotEmpty()) {
                    val caption = intent.getStringExtra(Intent.EXTRA_TEXT)
                        ?: intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()
                        ?: intent.getStringExtra(Intent.EXTRA_SUBJECT)
                        ?: ""
                    return mapOf(
                        "action" to "share",
                        "images" to savedPaths,
                        "imagePath" to savedPaths.joinToString("|"),
                        "note" to caption.trim(),
                        "type" to "single"
                    )
                }
            }
        }

        // 2. Check for Share Sheet text (ACTION_SEND with text/plain or general text)
        if (intent.action == Intent.ACTION_SEND) {
            val text = intent.getStringExtra(Intent.EXTRA_TEXT)
                ?: intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()
                ?: intent.getStringExtra(Intent.EXTRA_SUBJECT)
            if (!text.isNullOrEmpty()) {
                return mapOf(
                    "action" to "share",
                    "note" to text.trim(),
                    "type" to "single"
                )
            }
        }

        // 2. Check for deep links (URI scheme: notekar://...)
        val uri = intent.data
        if (uri != null && uri.scheme.equals("notekar", ignoreCase = true)) {
            val host = uri.host?.lowercase(Locale.ROOT) ?: ""
            val path = (uri.path ?: "").removePrefix("/").lowercase(Locale.ROOT)
            val actionKey = if (host.isNotEmpty()) host else path

            val note = uri.getQueryParameter("note")
                ?: uri.getQueryParameter("text")
                ?: uri.getQueryParameter("msg")
                ?: ""
            val typeParam = uri.getQueryParameter("type")?.lowercase(Locale.ROOT)
            val pageParam = uri.getQueryParameter("page")?.lowercase(Locale.ROOT)

            return when (actionKey) {
                "log" -> {
                    val logType = when (typeParam) {
                        "in" -> "in"
                        "out" -> "out"
                        "note" -> "note"
                        else -> "single"
                    }
                    mapOf(
                        "action" to "log",
                        "type" to logType,
                        "note" to note
                    )
                }

                "in" -> mapOf(
                    "action" to "in",
                    "type" to "in",
                    "note" to note
                )

                "out" -> mapOf(
                    "action" to "out",
                    "type" to "out",
                    "note" to note
                )

                "note" -> mapOf(
                    "action" to "note",
                    "type" to "note",
                    "note" to note
                )

                "single" -> mapOf(
                    "action" to "single",
                    "type" to "single",
                    "note" to note
                )

                "open" -> mapOf(
                    "action" to "open",
                    "page" to (pageParam ?: "home")
                )

                "reflect", "reflection", "mindful" -> mapOf(
                    "action" to "reflect"
                )

                "history" -> mapOf(
                    "action" to "open",
                    "page" to "history"
                )

                "checkpoint", "checkpoints" -> mapOf(
                    "action" to "checkpoint"
                )

                "settings" -> mapOf(
                    "action" to "open",
                    "page" to "settings"
                )

                "stats" -> mapOf(
                    "action" to "open",
                    "page" to "stats"
                )

                "sobriety" -> mapOf(
                    "action" to "open",
                    "page" to "sobriety"
                )

                "life-audit", "lifeaudit", "audit" -> mapOf(
                    "action" to "open",
                    "page" to "life-audit"
                )

                else -> {
                    val normalized = normalizeAction(actionKey)
                    if (normalized != null) {
                        mapOf("action" to normalized, "note" to note)
                    } else {
                        mapOf("action" to "open", "page" to actionKey)
                    }
                }
            }
        }

        // 3. Fallback to standard actionFromIntent
        val action = actionFromIntent(intent)
        if (action != null) {
            return mapOf("action" to action)
        }

        return null
    }

    private fun actionFromIntent(intent: Intent?): String? {
        if (intent == null) return null
        intent.getStringExtra(EXTRA_LAUNCH_ACTION)?.let { return normalizeAction(it) }
        return when (intent.action) {
            ACTION_NOTE -> "note"
            ACTION_MOMENT -> "single"
            ACTION_SINGLE -> "single"
            ACTION_IN -> "in"
            ACTION_OUT -> "out"
            ACTION_HISTORY -> "history"
            ACTION_TOGGLE_SESSION -> "session"
            ACTION_MANUAL_ENTRY -> "log_with_note"
            ACTION_SEARCH -> "search"
            ACTION_CAPTURE_ALIVE -> "capture_alive"
            else -> actionFromUri(intent.data)
        }
    }

    private fun actionFromUri(uri: Uri?): String? {
        if (uri == null) return null
        uri.getQueryParameter("action")?.let { return normalizeAction(it) }
        return normalizeAction(uri.lastPathSegment ?: uri.host ?: "")
    }

    private fun normalizeAction(value: String): String? {
        return when (value.trim().lowercase()) {
            "open", "home" -> null
            "history" -> "history"
            "settings", "setting" -> "settings"
            "whats-new", "whatsnew", "what-is-new", "new" -> "whats-new"
            "changelog", "changes" -> "changelog"
            "note", "new-note" -> "note"
            "log_with_note", "log-with-note", "moment_note" -> "log_with_note"
            "moment", "new-moment", "log", "single" -> "single"
            "in", "check-in", "clock-in" -> "in"
            "out", "check-out", "clock-out" -> "out"
            "updates", "update", "releases", "release" -> "releases"
            "sobriety" -> "sobriety"
            "life-audit", "lifeaudit", "audit" -> "life-audit"
            "checkpoint", "checkpoints" -> "checkpoint"
            "session", "session_start", "toggle_session" -> "session"
            "search" -> "search"
            "manual_entry", "manual-entry" -> "log_with_note"
            "capture-alive", "capture_alive" -> "capture_alive"
            else -> null
        }
    }

    private fun setAppIconStyle(style: String) {
        val aliases = mapOf(
            "default" to "app.notekar.notekar.DefaultIconAlias",
            "black" to "app.notekar.notekar.IconBlackAlias",
            "blue" to "app.notekar.notekar.IconBlueAlias",
            "gold" to "app.notekar.notekar.IconGoldAlias",
            "green" to "app.notekar.notekar.IconGreenAlias",
            "orange" to "app.notekar.notekar.IconOrangeAlias",
            "red" to "app.notekar.notekar.IconRedAlias",
            "purple" to "app.notekar.notekar.IconPurpleAlias",
            "godmode" to "app.notekar.notekar.IconGodModeAlias"
        )
        val selected = aliases[style] ?: aliases.getValue("default")
        aliases.values.forEach { aliasName ->
            packageManager.setComponentEnabledSetting(
                ComponentName(this, aliasName),
                if (aliasName == selected) {
                    PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                } else {
                    PackageManager.COMPONENT_ENABLED_STATE_DISABLED
                },
                PackageManager.DONT_KILL_APP
            )
        }
    }

    private fun canUsePrivacyLock(): Boolean {
        val keyguard = getSystemService(KeyguardManager::class.java)
        return keyguard?.isDeviceSecure == true
    }

    private fun authenticatePrivacyLock(result: MethodChannel.Result) {
        if (!canUsePrivacyLock()) {
            result.success(false)
            return
        }
        if (pendingPrivacyResult != null) {
            result.error("AUTH_BUSY", "A privacy lock prompt is already open", null)
            return
        }
        val keyguard = getSystemService(KeyguardManager::class.java)
        val intent = keyguard?.createConfirmDeviceCredentialIntent(
            "Turn on App Lock",
            "Confirm your Android screen lock to protect NoteKar."
        )
        if (intent == null) {
            result.success(false)
            return
        }
        pendingPrivacyResult = result
        try {
            startActivityForResult(intent, PRIVACY_LOCK_REQUEST)
        } catch (error: Exception) {
            pendingPrivacyResult = null
            result.error("AUTH_FAILED", error.message, null)
        }
    }

    private fun showUpdateNotification(title: String, body: String, url: String) {
        if (!canPostNotifications()) return
        val notificationManager = getSystemService(NotificationManager::class.java)
        NotificationConsistencyManager.setupChannels(this)
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val notification = NotificationCompat.Builder(this, UPDATE_CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_notekar)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setContentIntent(pendingIntent)
            .setAutoCancel(true)
            .build()
        notificationManager.notify(UPDATE_NOTIFICATION_ID, notification)
    }

    private fun requestNotificationPermission(
        result: MethodChannel.Result
    ) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            result.success(true)
            return
        }

        if (canPostNotifications()) {
            result.success(true)
            return
        }

        if (pendingNotificationResult != null) {
            result.error(
                "PERMISSION_BUSY",
                "A notification permission request is already open",
                null
            )
            return
        }

        pendingNotificationResult = result

        requestPermissions(
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            NOTIFICATION_PERMISSION_REQUEST
        )
    }

    private fun canPostNotifications(): Boolean {
        return Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
                checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
    }

    private fun openAutoStartSettings(): Boolean {
        val manufacturer = Build.MANUFACTURER.lowercase()
        val intents = listOf(
            // Xiaomi
            Intent().setComponent(
                ComponentName(
                    "com.miui.securitycenter",
                    "com.miui.permcenter.autostart.AutoStartManagementActivity"
                )
            ),
            // Oppo
            Intent().setComponent(
                ComponentName(
                    "com.coloros.safecenter",
                    "com.coloros.safecenter.permission.startup.StartupAppListActivity"
                )
            ),
            Intent().setComponent(
                ComponentName(
                    "com.oppo.safe",
                    "com.oppo.safe.permission.startup.StartupAppListActivity"
                )
            ),
            Intent().setComponent(
                ComponentName(
                    "com.coloros.safecenter",
                    "com.coloros.safecenter.permission.startupapp.StartupAppListActivity"
                )
            ),
            // Vivo
            Intent().setComponent(
                ComponentName(
                    "com.iqoo.secure",
                    "com.iqoo.secure.ui.phoneoptimize.AddWhiteListActivity"
                )
            ),
            Intent().setComponent(
                ComponentName(
                    "com.iqoo.secure",
                    "com.iqoo.secure.ui.phoneoptimize.BgStartUpManager"
                )
            ),
            Intent().setComponent(
                ComponentName(
                    "com.vivo.permissionmanager",
                    "com.vivo.permissionmanager.activity.BgStartUpManagerActivity"
                )
            ),
            // Huawei
            Intent().setComponent(
                ComponentName(
                    "com.huawei.systemmanager",
                    "com.huawei.systemmanager.optimize.process.ProtectActivity"
                )
            ),
            Intent().setComponent(
                ComponentName(
                    "com.huawei.systemmanager",
                    "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity"
                )
            ),
            // OnePlus
            Intent().setComponent(
                ComponentName(
                    "com.oneplus.security",
                    "com.oneplus.security.chainlaunch.AppBootLaunchActivity"
                )
            ),
            // Asus
            Intent().setComponent(
                ComponentName(
                    "com.asus.mobilemanager",
                    "com.asus.mobilemanager.entry.FunctionActivity"
                )
            )
        )

        for (intent in intents) {
            try {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(intent)
                return true
            } catch (_: Exception) {
            }
        }

        // Fallback: open App Info settings
        try {
            val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.parse("package:${packageName}")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            return true
        } catch (_: Exception) {
            return false
        }
    }

    private fun canInstallPackages(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            packageManager.canRequestPackageInstalls()
        } else {
            true
        }
    }

    private fun openInstallPermissionSettings(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            try {
                val intent = Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES).apply {
                    data = Uri.parse("package:${packageName}")
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                startActivity(intent)
                true
            } catch (e: Exception) {
                false
            }
        } else {
            true
        }
    }

    private fun installApk(filePath: String): Boolean {
        val file = File(filePath)
        if (!file.exists()) return false

        val intent = Intent(Intent.ACTION_VIEW).apply {
            val apkUri = FileProvider.getUriForFile(
                applicationContext,
                "${packageName}.fileprovider",
                file
            )
            setDataAndType(apkUri, "application/vnd.android.package-archive")
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }

        return try {
            startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    private fun getFileSha256(filePath: String): String? {
        val file = File(filePath)
        if (!file.exists()) return null
        return try {
            val digest = java.security.MessageDigest.getInstance("SHA-256")
            file.inputStream().use { input ->
                val buffer = ByteArray(8192)
                var bytesRead = input.read(buffer)
                while (bytesRead != -1) {
                    digest.update(buffer, 0, bytesRead)
                    bytesRead = input.read(buffer)
                }
            }
            digest.digest().joinToString("") { "%02x".format(it) }
        } catch (e: Exception) {
            null
        }
    }

    companion object {
        private var activeChannel: MethodChannel? = null

        fun notifyBackgroundLogRecorded() {
            try {
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    activeChannel?.invokeMethod("onBackgroundLogRecorded", null)
                }
            } catch (_: Exception) {
            }
        }

        fun notifyModeChanged(newMode: String) {
            try {
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    activeChannel?.invokeMethod("onModeChanged", newMode)
                }
            } catch (_: Exception) {
            }
        }

        fun updatePersistentControlPanel(context: Context) {
            showPersistentControlPanel(context)
            try {
                FloatingBubbleTileService.requestTileUpdate(context)
            } catch (_: Exception) {}
        }

        private const val OPEN_TEXT_FILE_REQUEST = 4021
        private const val NOTIFICATION_PERMISSION_REQUEST = 4022
        private const val PRIVACY_LOCK_REQUEST = 4023
        private const val AUDIO_PERMISSION_REQUEST = 4024
        private const val CAMERA_PERMISSION_REQUEST = 4025
        private const val UPDATE_NOTIFICATION_ID = 3100
        private const val PERSISTENT_NOTIFICATION_ID = 3105
        private const val UPDATE_CHANNEL_ID =
            NotificationConsistencyManager.CHANNEL_DEFAULT_REMINDERS
        private const val PERSISTENT_CHANNEL_ID =
            NotificationConsistencyManager.CHANNEL_HIGH_ONGOING
        const val EXTRA_LAUNCH_ACTION = "app.notekar.notekar.extra.LAUNCH_ACTION"
        const val ACTION_NOTE = "app.notekar.notekar.ACTION_NOTE"
        const val ACTION_MOMENT = "app.notekar.notekar.ACTION_MOMENT"
        const val ACTION_SINGLE = "app.notekar.notekar.ACTION_SINGLE"
        const val ACTION_IN = "app.notekar.notekar.ACTION_IN"
        const val ACTION_OUT = "app.notekar.notekar.ACTION_OUT"
        const val ACTION_HISTORY = "app.notekar.notekar.ACTION_HISTORY"
        const val ACTION_TOGGLE_SESSION = "app.notekar.notekar.ACTION_TOGGLE_SESSION"
        const val ACTION_MANUAL_ENTRY = "app.notekar.notekar.ACTION_MANUAL_ENTRY"
        const val ACTION_SEARCH = "app.notekar.notekar.ACTION_SEARCH"
        const val ACTION_CAPTURE_ALIVE = "app.notekar.notekar.ACTION_CAPTURE_ALIVE"

        fun showPersistentControlPanel(context: Context) {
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

            val manager =
                context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            NotificationConsistencyManager.setupChannels(context)

            val widgetPrefs = context.getSharedPreferences(
                NoteKarWidgetProvider.PREFS_NAME,
                Context.MODE_PRIVATE
            )
            val todayCount = widgetPrefs.getInt(NoteKarWidgetProvider.KEY_TODAY_COUNT, 0)
            val mode = widgetPrefs.getString(NoteKarWidgetProvider.KEY_MODE, "two-way") ?: "two-way"
            val nextAction =
                widgetPrefs.getString(NoteKarWidgetProvider.KEY_NEXT_ACTION, "in") ?: "in"
            val lastTimestamp = widgetPrefs.getLong(NoteKarWidgetProvider.KEY_LAST_TIMESTAMP, 0L)
            val activeCategory =
                widgetPrefs.getString(NoteKarWidgetProvider.KEY_ACTIVE_CATEGORY, "All") ?: "All"
            val sobrietyEnabled =
                widgetPrefs.getBoolean(NoteKarWidgetProvider.KEY_SOBRIETY_ENABLED, false)
            val streakDays = widgetPrefs.getString(NoteKarWidgetProvider.KEY_STREAK_DAYS, "") ?: ""
            val totalTracked =
                widgetPrefs.getString(NoteKarWidgetProvider.KEY_TOTAL_TRACKED, "0m") ?: "0m"
            val totalWasted =
                widgetPrefs.getString(NoteKarWidgetProvider.KEY_TOTAL_WASTED, "0m") ?: "0m"
            val focusRatio =
                widgetPrefs.getInt(NoteKarWidgetProvider.KEY_FOCUS_RATIO, 0)

            val outIntent = Intent(context, NoteKarWidgetProvider::class.java).apply {
                action = NoteKarWidgetProvider.ACTION_LOG_BG
                putExtra(NoteKarWidgetProvider.EXTRA_LOG_TYPE, "out")
            }
            val outPending = PendingIntent.getBroadcast(
                context,
                1002,
                outIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val mainIntent = Intent(context, MainActivity::class.java)
            val mainPending = PendingIntent.getActivity(
                context,
                1000,
                mainIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val isTwoWay = mode == "two-way"
            val isCurrentlyIn = isTwoWay && nextAction == "out"
            val isPaused = widgetPrefs.getBoolean(NoteKarWidgetProvider.KEY_IS_PAUSED, false)
            val pausedAt = widgetPrefs.getLong(NoteKarWidgetProvider.KEY_PAUSED_AT, 0L)

            val categorySuffix =
                if (activeCategory != "All" && activeCategory.isNotEmpty()) " • $activeCategory" else ""

            val title = when {
                isCurrentlyIn && isPaused -> "⏸ PAUSED$categorySuffix"
                isCurrentlyIn -> "🟢 IN$categorySuffix"
                isTwoWay -> "⚪ Ready$categorySuffix"
                else -> "⚡ Single Mode$categorySuffix"
            }

            val formattedTime = if (lastTimestamp > 0L) {
                SimpleDateFormat("h:mm a", Locale.getDefault()).format(Date(lastTimestamp))
            } else ""

            val hasAuditData = totalTracked != "0m" || totalWasted != "0m"
            val auditSummary = if (hasAuditData) {
                "Today: $totalTracked Conscious • $totalWasted Mortal Drift"
            } else {
                "$todayCount moments today"
            }

            val contentText = when {
                isCurrentlyIn && isPaused ->
                    "Session Paused • Tap Resume to continue"

                isCurrentlyIn && formattedTime.isNotEmpty() ->
                    "Active since $formattedTime • $auditSummary"

                sobrietyEnabled && streakDays.isNotEmpty() ->
                    "Clean: $streakDays • $auditSummary"

                todayCount > 0 || hasAuditData ->
                    auditSummary

                else ->
                    "Ready to log • Tap actions below to record instantly"
            }

            val expandedText = buildString {
                append("Status: ").append(
                    when {
                        isCurrentlyIn && isPaused -> "Session Paused"
                        isCurrentlyIn -> "Active Session"
                        else -> "Standby"
                    }
                )
                if (categorySuffix.isNotEmpty()) append(" ($activeCategory)")
                append("\n")
                if (formattedTime.isNotEmpty()) {
                    append(if (isCurrentlyIn) "Session started: " else "Last recorded: ").append(
                        formattedTime
                    ).append("\n")
                }
                if (hasAuditData) {
                    append("Conscious: ").append(totalTracked)
                        .append(" • Mortal Drift: ").append(totalWasted)
                    if (focusRatio > 0) {
                        append(" (").append(focusRatio).append("% Intentional)")
                    }
                    append("\n")
                }
                append("Today's Total: ").append(todayCount).append(" moments")
                if (sobrietyEnabled && streakDays.isNotEmpty()) {
                    append("\nSobriety streak: ").append(streakDays)
                }
            }

            val pillText = when {
                isCurrentlyIn && isPaused -> "PAUSED"
                isCurrentlyIn -> "LIVE"
                isTwoWay -> "READY"
                else -> "SINGLE"
            }
            val customView = android.widget.RemoteViews(
                context.packageName,
                R.layout.notekar_ios27_notification
            ).apply {
                setTextViewText(R.id.nk_notif_pill, pillText)
                setTextViewText(R.id.nk_notif_title, title)
                setTextViewText(R.id.nk_notif_body, contentText)
                if (isCurrentlyIn && !isPaused && lastTimestamp > 0L) {
                    val elapsedBase = android.os.SystemClock.elapsedRealtime() -
                        (System.currentTimeMillis() - lastTimestamp).coerceAtLeast(0L)
                    setViewVisibility(R.id.nk_notif_chronometer, android.view.View.VISIBLE)
                    setChronometer(R.id.nk_notif_chronometer, elapsedBase, null, true)
                } else {
                    setViewVisibility(R.id.nk_notif_chronometer, android.view.View.GONE)
                }
            }

            val builder = NotificationCompat.Builder(context, PERSISTENT_CHANNEL_ID)
                .setSmallIcon(R.drawable.ic_stat_notekar)
                .setContentTitle(title)
                .setContentText(contentText)
                .setCustomContentView(customView)
                .setStyle(NotificationCompat.DecoratedCustomViewStyle())
                .setColorized(false)
                .setPriority(NotificationCompat.PRIORITY_LOW)
                .setContentIntent(mainPending)
                .setOngoing(true)
                .setOnlyAlertOnce(true)
                .setSilent(true)
                .setSound(null)
            val publicBuilder = NotificationCompat.Builder(context, PERSISTENT_CHANNEL_ID)
                .setSmallIcon(R.drawable.ic_stat_notekar)
                .setContentTitle(title)
                .setContentText(contentText)
                .setContentIntent(mainPending)
                .setOngoing(true)
                .setPriority(NotificationCompat.PRIORITY_LOW)

            if (isCurrentlyIn && !isPaused && lastTimestamp > 0L) {
                builder.setUsesChronometer(true)
                builder.setWhen(lastTimestamp)
                builder.setShowWhen(true)
                publicBuilder.setUsesChronometer(true)
                publicBuilder.setWhen(lastTimestamp)
                publicBuilder.setShowWhen(true)
            } else {
                builder.setUsesChronometer(false)
                builder.setShowWhen(false)
                publicBuilder.setUsesChronometer(false)
                publicBuilder.setShowWhen(false)
            }

            builder.setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            builder.setPublicVersion(publicBuilder.build())

            val pauseIntent = Intent(context, NoteKarWidgetProvider::class.java).apply {
                action = NoteKarWidgetProvider.ACTION_PAUSE_RESUME_BG
            }
            val pausePending = PendingIntent.getBroadcast(
                context,
                1005,
                pauseIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val captureIntent = Intent(context, CaptureAliveActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            }
            val capturePending = PendingIntent.getActivity(
                context,
                1009,
                captureIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val singleLogIntent = Intent(context, NoteKarWidgetProvider::class.java).apply {
                action = NoteKarWidgetProvider.ACTION_LOG_BG
                putExtra(NoteKarWidgetProvider.EXTRA_LOG_TYPE, "single")
            }
            val singleLogPending = PendingIntent.getBroadcast(
                context,
                1007,
                singleLogIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val flutterPrefs =
                context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val notifLogBehavior =
                flutterPrefs.getString("flutter.notif_log_action", "popup") ?: "popup"
            val singleLogActionPending = if (notifLogBehavior == "popup") {
                val intent = Intent(context, QuickNoteActivity::class.java).apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                    putExtra(QuickNoteActivity.EXTRA_LOG_TYPE, "single")
                }
                PendingIntent.getActivity(
                    context,
                    1007,
                    intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
            } else {
                singleLogPending
            }

            val bubbleIntent = Intent(context, FloatingBubbleReceiver::class.java).apply {
                action = FloatingBubbleReceiver.ACTION_TOGGLE_BUBBLE
            }
            val bubblePending = PendingIntent.getBroadcast(
                context,
                1010,
                bubbleIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            if (isCurrentlyIn) {
                if (Build.VERSION.SDK_INT >= 36 && !isPaused && lastTimestamp > 0L) {
                    val actions = listOf(
                        android.app.Notification.Action.Builder(
                            android.graphics.drawable.Icon.createWithResource(context, R.drawable.ic_notif_stop),
                            "Log OUT",
                            outPending
                        ).build(),
                        android.app.Notification.Action.Builder(
                            android.graphics.drawable.Icon.createWithResource(context, R.drawable.ic_notif_pause),
                            "Pause",
                            pausePending
                        ).build(),
                        android.app.Notification.Action.Builder(
                            android.graphics.drawable.Icon.createWithResource(context, R.drawable.ic_tile_capture_alive),
                            "Capture",
                            capturePending
                        ).build()
                    )
                    val liveNotif = NkLiveNotificationHelper.buildSessionNotification(
                        context = context,
                        channelId = PERSISTENT_CHANNEL_ID,
                        title = title,
                        contentText = contentText,
                        progress = focusRatio.coerceIn(0, 100),
                        contentIntent = mainPending,
                        ongoing = true,
                        whenMillis = lastTimestamp,
                        shortCriticalText = activeCategory.take(8),
                        actions = actions,
                        usesChronometer = true
                    )
                    manager.notify(PERSISTENT_NOTIFICATION_ID, liveNotif)
                    return
                }
                builder.addAction(R.drawable.ic_notif_stop, "Log OUT", outPending)
                builder.addAction(
                    if (isPaused) R.drawable.ic_notif_play else R.drawable.ic_notif_pause,
                    if (isPaused) "Resume" else "Pause",
                    pausePending
                )
                builder.addAction(R.drawable.ic_tile_capture_alive, "Capture", capturePending)
            } else {
                builder.addAction(R.drawable.ic_notif_log, "Log", singleLogActionPending)
                builder.addAction(R.drawable.ic_tile_capture_alive, "Capture", capturePending)
                builder.addAction(R.drawable.ic_tile_bubble, "Bubble", bubblePending)
            }

            manager.notify(PERSISTENT_NOTIFICATION_ID, builder.build())
        }

        fun cancelPersistentControlPanel(context: Context) {
            val manager =
                context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.cancel(PERSISTENT_NOTIFICATION_ID)
        }
    }
}
