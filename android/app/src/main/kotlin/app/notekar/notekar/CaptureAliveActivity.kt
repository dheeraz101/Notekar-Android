package app.notekar.notekar

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.media.MediaMetadataRetriever
import android.media.MediaPlayer
import android.net.Uri
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.text.InputType
import android.util.Log
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import android.widget.EditText
import android.widget.FrameLayout
import android.widget.HorizontalScrollView
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import android.widget.VideoView
import androidx.activity.ComponentActivity
import androidx.camera.core.Camera
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageCapture
import androidx.camera.core.ImageCaptureException
import androidx.camera.core.Preview
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.video.FileOutputOptions
import androidx.camera.video.Quality
import androidx.camera.video.QualitySelector
import androidx.camera.video.Recorder
import androidx.camera.video.Recording
import androidx.camera.video.VideoCapture
import androidx.camera.video.VideoRecordEvent
import androidx.camera.view.PreviewView
import androidx.core.content.ContextCompat
import org.json.JSONArray
import java.io.File
import java.io.FileOutputStream
import java.util.Locale
import java.util.Random

/**
 * Native CameraX "Capture Alive" activity.
 *
 * - Tap (<250ms): Instant photo capture.
 * - Tap & Hold (<=10s): Video capture with circular progress ring & timer.
 * - Review Stage: Preview photo or looping video with audio mute/unmute toggle,
 *   Mode selector pills, quick #tag chips, and caption input -> saves into
 *   `filesDir/notekar_media/{images,videos}` as a `single` mode entry.
 */
class CaptureAliveActivity : ComponentActivity() {

    companion object {
        private const val TAG = "CaptureAlive"
        private const val REQ_PERMISSIONS = 2001
        private const val HOLD_THRESHOLD_MS = 250L
        private const val MAX_VIDEO_MS = 10_000L
        const val EXTRA_GOAL_ID = "goalId"
        const val EXTRA_CATEGORY = "category"
    }

    private var lensFacing = CameraSelector.LENS_FACING_BACK
    private var flashMode = ImageCapture.FLASH_MODE_OFF

    private var cameraProvider: ProcessCameraProvider? = null
    private var camera: Camera? = null
    private var imageCapture: ImageCapture? = null
    private var videoCapture: VideoCapture<Recorder>? = null
    private var activeRecording: Recording? = null

    private lateinit var rootContainer: FrameLayout
    private lateinit var captureStage: FrameLayout
    private lateinit var reviewStage: FrameLayout
    private lateinit var previewView: PreviewView

    private lateinit var flashBtn: TextView
    private lateinit var flipBtn: TextView
    private lateinit var timerPill: TextView
    private lateinit var hintPill: TextView
    private lateinit var shutterView: ShutterRingView

    // Review views
    private lateinit var reviewImage: ImageView
    private lateinit var reviewVideo: VideoView
    private lateinit var muteBtn: TextView
    private lateinit var captionInput: EditText
    private lateinit var modesRow: LinearLayout

    private var isRecording = false
    private var recordStartMs = 0L
    private var isMuted = false
    private var reviewMediaPlayer: MediaPlayer? = null

    private var stagedFile: File? = null
    private var stagedIsVideo = false
    private var stagedVideoDurationMs = 0L
    private var selectedCategory = "All"
    private var activeGoalId: String? = null

    private val mainHandler = Handler(Looper.getMainLooper())
    private var holdStartRunnable: Runnable? = null
    private var progressTickRunnable: Runnable? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        selectedCategory = intent.getStringExtra(EXTRA_CATEGORY)
            ?: getSharedPreferences(NoteKarWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
                .getString(NoteKarWidgetProvider.KEY_ACTIVE_CATEGORY, "All")
            ?: "All"
        activeGoalId = intent.getStringExtra(EXTRA_GOAL_ID)

        buildUi()

        if (hasCameraPermission()) {
            if (!hasAudioPermission()) {
                requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), REQ_PERMISSIONS)
            }
            startCamera()
        } else {
            val perms = mutableListOf(Manifest.permission.CAMERA)
            if (!hasAudioPermission()) perms.add(Manifest.permission.RECORD_AUDIO)
            requestPermissions(perms.toTypedArray(), REQ_PERMISSIONS)
        }
    }

    private fun hasCameraPermission(): Boolean =
        ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED

    private fun hasAudioPermission(): Boolean =
        ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_PERMISSIONS) {
            if (hasCameraPermission()) {
                startCamera()
            } else {
                Toast.makeText(this, "Camera permission required", Toast.LENGTH_SHORT).show()
                finish()
            }
        }
    }

    private fun buildUi() {
        val d = resources.displayMetrics.density

        rootContainer = FrameLayout(this).apply {
            setBackgroundColor(Color.BLACK)
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
        }

        // ---------------- CAPTURE STAGE ----------------
        captureStage = FrameLayout(this).apply {
            layoutParams = FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
        }

        previewView = PreviewView(this).apply {
            layoutParams = FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
            scaleType = PreviewView.ScaleType.FILL_CENTER
        }
        captureStage.addView(previewView)

        // Top glass pill bar
        val topBar = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT,
                Gravity.TOP
            ).apply {
                topMargin = (44 * d).toInt()
                leftMargin = (16 * d).toInt()
                rightMargin = (16 * d).toInt()
            }
        }

        val closeBtn = makeGlassPill("✕", d).apply {
            setOnClickListener { finish() }
        }
        topBar.addView(closeBtn)

        val spacer1 = View(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, 1, 1f)
        }
        topBar.addView(spacer1)

        timerPill = makeGlassPill("0:00 / 0:10", d).apply {
            visibility = View.GONE
            setTextColor(Color.parseColor("#FFFF453A"))
        }
        topBar.addView(timerPill)

        val spacer2 = View(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, 1, 1f)
        }
        topBar.addView(spacer2)

        flashBtn = makeGlassPill("⚡ Off", d).apply {
            setOnClickListener {
                flashMode = when (flashMode) {
                    ImageCapture.FLASH_MODE_OFF -> ImageCapture.FLASH_MODE_ON
                    ImageCapture.FLASH_MODE_ON -> ImageCapture.FLASH_MODE_AUTO
                    else -> ImageCapture.FLASH_MODE_OFF
                }
                text = when (flashMode) {
                    ImageCapture.FLASH_MODE_ON -> "⚡ On"
                    ImageCapture.FLASH_MODE_AUTO -> "⚡ Auto"
                    else -> "⚡ Off"
                }
                imageCapture?.flashMode = flashMode
            }
        }
        topBar.addView(flashBtn)

        val gap = View(this).apply {
            layoutParams = LinearLayout.LayoutParams((8 * d).toInt(), 1)
        }
        topBar.addView(gap)

        flipBtn = makeGlassPill("↻", d).apply {
            setOnClickListener {
                lensFacing = if (lensFacing == CameraSelector.LENS_FACING_BACK) {
                    CameraSelector.LENS_FACING_FRONT
                } else {
                    CameraSelector.LENS_FACING_BACK
                }
                bindCameraUseCases()
            }
        }
        topBar.addView(flipBtn)
        captureStage.addView(topBar)

        // Bottom shutter area
        val bottomArea = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            layoutParams = FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT,
                Gravity.BOTTOM
            ).apply {
                bottomMargin = (36 * d).toInt()
            }
        }

        hintPill = makeGlassPill("Tap photo • Hold video (≤10s)", d).apply {
            textSize = 11.5f
            setTextColor(Color.parseColor("#E6FFFFFF"))
        }
        bottomArea.addView(hintPill, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.WRAP_CONTENT,
            ViewGroup.LayoutParams.WRAP_CONTENT
        ).apply {
            bottomMargin = (16 * d).toInt()
        })

        shutterView = ShutterRingView(this).apply {
            val size = (86 * d).toInt()
            layoutParams = LinearLayout.LayoutParams(size, size)
            setOnTouchListener { _, event -> handleShutterTouch(event) }
        }
        bottomArea.addView(shutterView)
        captureStage.addView(bottomArea)

        rootContainer.addView(captureStage)

        // ---------------- REVIEW STAGE ----------------
        reviewStage = FrameLayout(this).apply {
            visibility = View.GONE
            layoutParams = FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
        }

        reviewImage = ImageView(this).apply {
            scaleType = ImageView.ScaleType.FIT_CENTER
            visibility = View.GONE
            layoutParams = FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
        }
        reviewStage.addView(reviewImage)

        reviewVideo = VideoView(this).apply {
            visibility = View.GONE
            layoutParams = FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT,
                Gravity.CENTER
            )
        }
        reviewStage.addView(reviewVideo)

        val reviewTop = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT,
                Gravity.TOP
            ).apply {
                topMargin = (44 * d).toInt()
                leftMargin = (16 * d).toInt()
                rightMargin = (16 * d).toInt()
            }
        }

        val retakeBtn = makeGlassPill("↺ Retake", d).apply {
            setOnClickListener { returnToCaptureStage() }
        }
        reviewTop.addView(retakeBtn)

        reviewTop.addView(View(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, 1, 1f)
        })

        muteBtn = makeGlassPill("🔊 Sound On", d).apply {
            visibility = View.GONE
            setOnClickListener {
                isMuted = !isMuted
                text = if (isMuted) "🔇 Muted" else "🔊 Sound On"
                val vol = if (isMuted) 0f else 1f
                try {
                    reviewMediaPlayer?.setVolume(vol, vol)
                } catch (_: Exception) {}
            }
        }
        reviewTop.addView(muteBtn)
        reviewStage.addView(reviewTop)

        // Bottom review caption + mode card
        val reviewCard = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            val pad = (16 * d).toInt()
            setPadding(pad, pad, pad, pad)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#E616171C"))
                cornerRadius = 24 * d
                setStroke((1 * d).toInt(), Color.parseColor("#33FFFFFF"))
            }
            layoutParams = FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT,
                Gravity.BOTTOM
            ).apply {
                leftMargin = (12 * d).toInt()
                rightMargin = (12 * d).toInt()
                bottomMargin = (24 * d).toInt()
            }
        }

        // Mode selector pills
        val modesScroll = HorizontalScrollView(this).apply {
            isHorizontalScrollBarEnabled = false
        }
        modesRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
        }
        modesScroll.addView(modesRow)
        reviewCard.addView(modesScroll, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.WRAP_CONTENT
        ).apply {
            bottomMargin = (10 * d).toInt()
        })
        populateModeChips(d)

        // Caption EditText
        captionInput = EditText(this).apply {
            hint = "Add a caption or #tag..."
            setHintTextColor(Color.parseColor("#88FFFFFF"))
            setTextColor(Color.WHITE)
            textSize = 14f
            inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_CAP_SENTENCES or InputType.TYPE_TEXT_FLAG_MULTI_LINE
            maxLines = 3
            val p = (12 * d).toInt()
            setPadding(p, p, p, p)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#26FFFFFF"))
                cornerRadius = 14 * d
            }
        }
        reviewCard.addView(captionInput, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.WRAP_CONTENT
        ).apply {
            bottomMargin = (12 * d).toInt()
        })

        // Save to History pill
        val saveBtn = TextView(this).apply {
            text = "Save to History"
            setTextColor(Color.WHITE)
            textSize = 15f
            typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
            gravity = Gravity.CENTER
            val vPad = (13 * d).toInt()
            setPadding(0, vPad, 0, vPad)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#FF0A84FF"))
                cornerRadius = 999 * d
            }
            setOnClickListener { saveAndFinish() }
        }
        reviewCard.addView(saveBtn)

        reviewStage.addView(reviewCard)
        rootContainer.addView(reviewStage)
        setContentView(rootContainer)
    }

    private fun makeGlassPill(label: String, d: Float): TextView {
        return TextView(this).apply {
            text = label
            setTextColor(Color.WHITE)
            textSize = 13f
            typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
            gravity = Gravity.CENTER
            val hPad = (14 * d).toInt()
            val vPad = (8 * d).toInt()
            setPadding(hPad, vPad, hPad, vPad)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#9916171C"))
                cornerRadius = 999 * d
                setStroke((1 * d).toInt(), Color.parseColor("#33FFFFFF"))
            }
        }
    }

    private fun populateModeChips(d: Float) {
        modesRow.removeAllViews()
        val prefs = getSharedPreferences(NoteKarWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(NoteKarWidgetProvider.KEY_AVAILABLE_CATEGORIES, null)
        val categories = mutableListOf<String>()
        if (!raw.isNullOrBlank()) {
            try {
                val arr = JSONArray(raw)
                for (i in 0 until arr.length()) {
                    val c = arr.optString(i).trim()
                    if (c.isNotEmpty() && !categories.contains(c)) categories.add(c)
                }
            } catch (_: Exception) {}
        }
        if (categories.isEmpty()) {
            categories.addAll(listOf("All", "Work", "Deep Focus", "Study", "Health", "Play"))
        }
        if (!categories.contains(selectedCategory)) {
            categories.add(0, selectedCategory)
        }

        for (cat in categories) {
            val isSelected = cat == selectedCategory
            val chip = TextView(this).apply {
                text = cat
                textSize = 12f
                typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
                setTextColor(if (isSelected) Color.WHITE else Color.parseColor("#CCFFFFFF"))
                val hPad = (12 * d).toInt()
                val vPad = (6 * d).toInt()
                setPadding(hPad, vPad, hPad, vPad)
                background = GradientDrawable().apply {
                    setColor(if (isSelected) Color.parseColor("#FF0A84FF") else Color.parseColor("#26FFFFFF"))
                    cornerRadius = 999 * d
                }
                setOnClickListener {
                    selectedCategory = cat
                    populateModeChips(d)
                }
            }
            modesRow.addView(chip, LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            ).apply {
                rightMargin = (8 * d).toInt()
            })
        }
    }

    private fun startCamera() {
        val future = ProcessCameraProvider.getInstance(this)
        future.addListener({
            try {
                cameraProvider = future.get()
                bindCameraUseCases()
            } catch (e: Exception) {
                Log.e(TAG, "Camera initialization failed", e)
                Toast.makeText(this, "Camera unavailable", Toast.LENGTH_SHORT).show()
                finish()
            }
        }, ContextCompat.getMainExecutor(this))
    }

    private fun bindCameraUseCases() {
        val provider = cameraProvider ?: return
        val selector = CameraSelector.Builder().requireLensFacing(lensFacing).build()

        val preview = Preview.Builder().build().also {
            it.surfaceProvider = previewView.surfaceProvider
        }

        imageCapture = ImageCapture.Builder()
            .setCaptureMode(ImageCapture.CAPTURE_MODE_MINIMIZE_LATENCY)
            .setFlashMode(flashMode)
            .build()

        val recorder = Recorder.Builder()
            .setQualitySelector(QualitySelector.from(Quality.HD))
            .build()
        videoCapture = VideoCapture.withOutput(recorder)

        try {
            provider.unbindAll()
            camera = provider.bindToLifecycle(this, selector, preview, imageCapture, videoCapture)
        } catch (e: Exception) {
            Log.e(TAG, "Failed to bind CameraX use cases", e)
        }
    }

    private var videoStartedForCurrentPress = false

    private fun handleShutterTouch(event: MotionEvent): Boolean {
        when (event.action) {
            MotionEvent.ACTION_DOWN -> {
                videoStartedForCurrentPress = false
                shutterView.isPressedState = true
                shutterView.invalidate()
                holdStartRunnable?.let { mainHandler.removeCallbacks(it) }
                val r = Runnable {
                    videoStartedForCurrentPress = true
                    startVideoRecording()
                }
                holdStartRunnable = r
                mainHandler.postDelayed(r, HOLD_THRESHOLD_MS)
                return true
            }
            MotionEvent.ACTION_UP -> {
                shutterView.isPressedState = false
                holdStartRunnable?.let { mainHandler.removeCallbacks(it) }
                holdStartRunnable = null
                if (isRecording) {
                    stopVideoRecording()
                } else if (!videoStartedForCurrentPress) {
                    shutterView.progress = 0f
                    shutterView.invalidate()
                    takePhoto()
                }
                videoStartedForCurrentPress = false
                return true
            }
            MotionEvent.ACTION_CANCEL -> {
                shutterView.isPressedState = false
                holdStartRunnable?.let { mainHandler.removeCallbacks(it) }
                holdStartRunnable = null
                if (isRecording) {
                    stopVideoRecording()
                } else {
                    shutterView.progress = 0f
                    shutterView.invalidate()
                }
                videoStartedForCurrentPress = false
                return true
            }
        }
        return false
    }

    private fun takePhoto() {
        val capture = imageCapture ?: return
        val tempFile = File(cacheDir, "ca_photo_${System.currentTimeMillis()}.jpg")
        val outputOptions = ImageCapture.OutputFileOptions.Builder(tempFile).build()
        capture.takePicture(
            outputOptions,
            ContextCompat.getMainExecutor(this),
            object : ImageCapture.OnImageSavedCallback {
                override fun onImageSaved(outputFileResults: ImageCapture.OutputFileResults) {
                    stagedFile = tempFile
                    stagedIsVideo = false
                    stagedVideoDurationMs = 0L
                    showReviewStage()
                }

                override fun onError(exception: ImageCaptureException) {
                    Log.e(TAG, "Photo capture failed", exception)
                    Toast.makeText(this@CaptureAliveActivity, "Photo capture failed", Toast.LENGTH_SHORT).show()
                }
            }
        )
    }

    private fun startVideoRecording() {
        val vc = videoCapture ?: return
        if (isRecording) return

        val tempFile = File(cacheDir, "ca_video_${System.currentTimeMillis()}.mp4")
        val outputOptions = FileOutputOptions.Builder(tempFile).build()

        isRecording = true
        recordStartMs = System.currentTimeMillis()
        timerPill.visibility = View.VISIBLE
        hintPill.visibility = View.INVISIBLE

        var pending = vc.output.prepareRecording(this, outputOptions)
        try {
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
                pending = pending.withAudioEnabled()
            }
        } catch (_: SecurityException) {}

        try {
            activeRecording = pending.start(ContextCompat.getMainExecutor(this)) { event ->
            when (event) {
                is VideoRecordEvent.Finalize -> {
                    isRecording = false
                    stopProgressTicker()
                    timerPill.visibility = View.GONE
                    hintPill.visibility = View.VISIBLE
                    shutterView.progress = 0f
                    shutterView.isRecordingState = false
                    shutterView.invalidate()

                    if (!event.hasError() && tempFile.exists() && tempFile.length() > 0) {
                        stagedFile = tempFile
                        stagedIsVideo = true
                        stagedVideoDurationMs = (System.currentTimeMillis() - recordStartMs)
                            .coerceIn(500L, MAX_VIDEO_MS)
                        showReviewStage()
                    } else {
                        tempFile.delete()
                        Toast.makeText(this, "Video recording failed", Toast.LENGTH_SHORT).show()
                    }
                }
            }
        }
        } catch (_: SecurityException) {
            isRecording = false
            Toast.makeText(this, "Audio/Camera permission denied", Toast.LENGTH_SHORT).show()
            return
        }

        shutterView.isRecordingState = true
        startProgressTicker()
    }

    private fun stopVideoRecording() {
        stopProgressTicker()
        try {
            activeRecording?.stop()
        } catch (_: Exception) {}
        activeRecording = null
    }

    private fun startProgressTicker() {
        stopProgressTicker()
        val ticker = object : Runnable {
            override fun run() {
                if (!isRecording) return
                val elapsed = System.currentTimeMillis() - recordStartMs
                val ratio = (elapsed.toFloat() / MAX_VIDEO_MS.toFloat()).coerceIn(0f, 1f)
                shutterView.progress = ratio
                shutterView.invalidate()
                val sec = (elapsed / 1000).toInt().coerceAtMost(10)
                timerPill.text = String.format(Locale.ROOT, "0:%02d / 0:10", sec)
                if (elapsed >= MAX_VIDEO_MS) {
                    stopVideoRecording()
                } else {
                    mainHandler.postDelayed(this, 33L)
                }
            }
        }
        progressTickRunnable = ticker
        mainHandler.post(ticker)
    }

    private fun stopProgressTicker() {
        progressTickRunnable?.let { mainHandler.removeCallbacks(it) }
        progressTickRunnable = null
    }

    private fun showReviewStage() {
        val file = stagedFile ?: return
        captureStage.visibility = View.GONE
        reviewStage.visibility = View.VISIBLE

        if (stagedIsVideo) {
            reviewImage.visibility = View.GONE
            reviewVideo.visibility = View.VISIBLE
            muteBtn.visibility = View.VISIBLE
            isMuted = false
            muteBtn.text = "🔊 Sound On"
            reviewVideo.setVideoURI(Uri.fromFile(file))
            reviewVideo.setOnPreparedListener { mp ->
                reviewMediaPlayer = mp
                mp.isLooping = true
                val vol = if (isMuted) 0f else 1f
                mp.setVolume(vol, vol)
                reviewVideo.start()
            }
        } else {
            reviewVideo.visibility = View.GONE
            muteBtn.visibility = View.GONE
            reviewImage.visibility = View.VISIBLE
            val path = file.absolutePath
            java.util.concurrent.Executors.newSingleThreadExecutor().execute {
                val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                BitmapFactory.decodeFile(path, bounds)
                var sampleSize = 1
                val maxDim = maxOf(bounds.outWidth, bounds.outHeight)
                while (maxDim / sampleSize > 1920) {
                    sampleSize *= 2
                }
                val opts = BitmapFactory.Options().apply { inSampleSize = sampleSize }
                val bmp = BitmapFactory.decodeFile(path, opts)
                mainHandler.post {
                    if (!isDestroyed && !isFinishing && bmp != null) {
                        reviewImage.setImageBitmap(bmp)
                    }
                }
            }
        }
    }

    private fun returnToCaptureStage() {
        try {
            reviewVideo.stopPlayback()
        } catch (_: Exception) {}
        reviewMediaPlayer = null
        stagedFile?.delete()
        stagedFile = null
        reviewStage.visibility = View.GONE
        captureStage.visibility = View.VISIBLE
    }

    private fun saveAndFinish() {
        val src = stagedFile ?: return
        val ts = System.currentTimeMillis()
        val rand = String.format(Locale.ROOT, "%06d", Random().nextInt(1_000_000))
        val caption = captionInput.text?.toString()?.trim() ?: ""

        try {
            var relImagePath: String? = null
            var relVideoPath: String? = null
            var relThumbPath: String? = null

            if (stagedIsVideo) {
                val videosDir = File(filesDir, "notekar_media/videos").apply { mkdirs() }
                val targetVideo = File(videosDir, "vid_${ts}_$rand.mp4")
                src.copyTo(targetVideo, overwrite = true)
                relVideoPath = "videos/${targetVideo.name}"

                // Extract thumbnail frame
                val thumbFile = File(videosDir, "thumb_${ts}_$rand.jpg")
                try {
                    val retriever = MediaMetadataRetriever()
                    retriever.setDataSource(targetVideo.absolutePath)
                    val frame = retriever.getFrameAtTime(0)
                    retriever.release()
                    if (frame != null) {
                        FileOutputStream(thumbFile).use { out ->
                            frame.compress(Bitmap.CompressFormat.JPEG, 85, out)
                        }
                        relThumbPath = "videos/${thumbFile.name}"
                    }
                } catch (e: Exception) {
                    Log.w(TAG, "Thumbnail generation failed", e)
                }
            } else {
                val imagesDir = File(filesDir, "notekar_media/images").apply { mkdirs() }
                val targetImg = File(imagesDir, "img_${ts}_$rand.jpg")
                src.copyTo(targetImg, overwrite = true)
                relImagePath = "images/${targetImg.name}"
            }

            src.delete()

            NoteKarWidgetProvider.performBackgroundLog(
                context = applicationContext,
                type = "single",
                note = caption,
                category = selectedCategory,
                imagePath = relImagePath,
                videoPath = relVideoPath,
                videoDurationMs = if (stagedIsVideo) stagedVideoDurationMs.toInt() else null,
                videoThumbnailPath = relThumbPath,
                goalId = activeGoalId
            )

            val prefs = getSharedPreferences(NoteKarWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit().apply {
                val previewRel = relImagePath ?: relThumbPath
                if (previewRel != null) {
                    putString(NoteKarWidgetProvider.KEY_LAST_PHOTO_PATH, previewRel)
                }
                if (relVideoPath != null) {
                    putString(NoteKarWidgetProvider.KEY_LAST_VIDEO_PATH, relVideoPath)
                    putInt(NoteKarWidgetProvider.KEY_LAST_VIDEO_DURATION_MS, stagedVideoDurationMs.toInt())
                } else {
                    remove(NoteKarWidgetProvider.KEY_LAST_VIDEO_PATH)
                    remove(NoteKarWidgetProvider.KEY_LAST_VIDEO_DURATION_MS)
                }
                apply()
            }

            NoteKarWidgetProvider.updateAllWidgets(applicationContext)
            MainActivity.updatePersistentControlPanel(applicationContext)
            Toast.makeText(
                this,
                if (stagedIsVideo) "Video moment saved!" else "Photo moment saved!",
                Toast.LENGTH_SHORT
            ).show()
        } catch (e: Exception) {
            Log.e(TAG, "Failed saving Capture Alive moment", e)
            Toast.makeText(this, "Save failed", Toast.LENGTH_SHORT).show()
        } finally {
            finish()
        }
    }

    override fun onDestroy() {
        stopProgressTicker()
        holdStartRunnable?.let { mainHandler.removeCallbacks(it) }
        try {
            activeRecording?.stop()
        } catch (_: Exception) {}
        activeRecording = null
        try {
            reviewVideo.stopPlayback()
        } catch (_: Exception) {}
        try {
            reviewMediaPlayer?.release()
        } catch (_: Exception) {}
        reviewMediaPlayer = null
        try {
            cameraProvider?.unbindAll()
        } catch (_: Exception) {}
        cameraProvider = null
        super.onDestroy()
    }

    private class ShutterRingView(context: Context) : View(context) {
        var progress: Float = 0f
        var isPressedState: Boolean = false
        var isRecordingState: Boolean = false

        private val ringBgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            color = Color.parseColor("#66FFFFFF")
        }
        private val ringProgressPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeCap = Paint.Cap.ROUND
            color = Color.parseColor("#FFFF3B30")
        }
        private val centerPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.FILL
            color = Color.WHITE
        }

        override fun onDraw(canvas: Canvas) {
            super.onDraw(canvas)
            val d = resources.displayMetrics.density
            val stroke = 5f * d
            ringBgPaint.strokeWidth = stroke
            ringProgressPaint.strokeWidth = stroke

            val cx = width / 2f
            val cy = height / 2f
            val radius = (minOf(width, height) / 2f) - stroke
            val oval = RectF(cx - radius, cy - radius, cx + radius, cy + radius)

            canvas.drawCircle(cx, cy, radius, ringBgPaint)

            if (isRecordingState && progress > 0f) {
                canvas.drawArc(oval, -90f, 360f * progress, false, ringProgressPaint)
            }

            centerPaint.color = if (isRecordingState) Color.parseColor("#FFFF3B30") else Color.WHITE
            val innerScale = if (isRecordingState) 0.56f else if (isPressedState) 0.72f else 0.78f
            canvas.drawCircle(cx, cy, radius * innerScale, centerPaint)
        }
    }
}
