package app.notekar.notekar

import android.animation.ObjectAnimator
import android.animation.PropertyValuesHolder
import android.animation.ValueAnimator
import android.app.Notification
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.ServiceInfo
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.SystemClock
import android.provider.Settings
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import android.view.animation.OvershootInterpolator
import android.widget.Chronometer
import android.widget.HorizontalScrollView
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import org.json.JSONArray
import java.util.Locale

class FloatingTimerService : Service() {

    enum class DockSide { LEFT, RIGHT }

    private var windowManager: WindowManager? = null
    private var floatingView: View? = null
    private var windowLayoutParams: WindowManager.LayoutParams? = null

    // Edge Line Dock components (slim vertical line handle)
    private var isDocked = false
    private var dockSide = DockSide.RIGHT
    private var edgeLineTouchWrapper: LinearLayout? = null
    private var edgeLineBar: LinearLayout? = null
    private var edgeLineBg: GradientDrawable? = null
    private var edgeLineGrip: View? = null

    // Dynamic Island Orb / Pill components
    private var circleContainer: LinearLayout? = null
    private var circleBg: GradientDrawable? = null
    private var circleIconView: ImageView? = null
    private var circleStatusDot: View? = null
    private var dotPulseAnimator: ObjectAnimator? = null
    private var circleChronometer: Chronometer? = null
    private var circleTimeText: TextView? = null
    private var circleSubText: TextView? = null

    // Bottom "✕" Dismiss Target components
    private var dismissTargetWrapper: LinearLayout? = null
    private var dismissTargetCircle: LinearLayout? = null
    private var dismissTargetIcon: TextView? = null
    private var dismissTargetLabel: TextView? = null
    private var isOverDismissTarget = false

    // Apple HIG Card components
    private var cardContainer: LinearLayout? = null
    private var cardCategoryBadge: TextView? = null
    private var cardGoalBadge: TextView? = null
    private var cardChronometer: Chronometer? = null
    private val tapHandler = Handler(Looper.getMainLooper())
    private var pendingSingleTap: Runnable? = null
    private var cardStaticTime: TextView? = null
    private var cardStatusLabel: TextView? = null
    private var cardModeToggle: TextView? = null
    private var cardGoalsRow: LinearLayout? = null
    private var cardGoalsScroll: HorizontalScrollView? = null
    private var cardPrimaryAction: TextView? = null
    private var cardPauseResumeAction: TextView? = null
    private var cardOutAction: TextView? = null
    private var cardActiveActionRow: LinearLayout? = null

    private var isExpanded = false
    private var selectedGoalId: String? = null
    private var selectedGoalTitle: String? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        instance = this
        startSilentForeground()
        try {
            UnlockReceiver.updateUnlockReceiver(this)
        } catch (_: Exception) {}
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(this)) {
            stopSelf()
            return
        }
        createFloatingView()
    }

    private fun startSilentForeground() {
        try {
            NotificationConsistencyManager.setupChannels(this)
            val channelId = NotificationConsistencyManager.CHANNEL_HIGH_ONGOING

            val notification = NkLiveNotificationHelper.buildSessionNotification(
                context = this,
                channelId = channelId,
                title = "NoteKar Bubble Active",
                contentText = "Tap bubble or QS tile to manage",
                progress = 0,
                ongoing = true
            )

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(
                    1099,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
                )
            } else {
                startForeground(1099, notification)
            }
        } catch (_: Exception) {
            try {
                val fallback = androidx.core.app.NotificationCompat.Builder(
                    this,
                    NotificationConsistencyManager.CHANNEL_HIGH_ONGOING
                )
                    .setSmallIcon(R.drawable.ic_stat_notekar)
                    .setContentTitle("NoteKar Bubble Active")
                    .setOngoing(true)
                    .build()
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                    startForeground(
                        1099,
                        fallback,
                        ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
                    )
                } else {
                    startForeground(1099, fallback)
                }
            } catch (_: Exception) {}
        }
    }

    private var undockAnimator: ValueAnimator? = null

    private fun readFlutterNumber(prefs: SharedPreferences, key: String, defaultVal: Float): Float {
        val raw = prefs.all[key] ?: return defaultVal
        return when (raw) {
            is Number -> raw.toFloat()
            is String -> {
                val prefix = "VGhpcyBpcyB0aGUgcHJlZml4IGZvciBEb3VibGUu"
                val numStr = if (raw.startsWith(prefix)) raw.removePrefix(prefix) else raw
                numStr.toFloatOrNull() ?: defaultVal
            }
            else -> defaultVal
        }
    }

    private fun getBubbleDiameterPx(density: Float): Int {
        val flutterPrefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val sizePref = flutterPrefs.getString("flutter.floating_bubble_size", "medium") ?: "medium"
        val dp = when (sizePref.lowercase(Locale.ROOT)) {
            "small" -> 48f
            "large" -> 66f
            else -> 56f
        }
        return (dp * density).toInt()
    }

    private fun applyEdgeAndBubblePreferences(density: Float) {
        val flutterPrefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val edgeWidthDp = readFlutterNumber(flutterPrefs, "flutter.floating_edge_width_dp", 5f).coerceIn(3f, 12f)
        val edgeHeightDp = readFlutterNumber(flutterPrefs, "flutter.floating_edge_height_dp", 68f).coerceIn(40f, 120f)
        val edgeOpacityPct = readFlutterNumber(flutterPrefs, "flutter.floating_edge_opacity", 85f).coerceIn(35f, 100f)

        val edgeTouchWidth = (32 * density).toInt()
        val edgeBarWidth = (edgeWidthDp * density).toInt()
        val edgeLineHeight = (edgeHeightDp * density).toInt()

        edgeLineTouchWrapper?.layoutParams = LinearLayout.LayoutParams(edgeTouchWidth, edgeLineHeight)
        edgeLineBar?.layoutParams = LinearLayout.LayoutParams(edgeBarWidth, ViewGroup.LayoutParams.MATCH_PARENT)
        edgeLineBar?.alpha = edgeOpacityPct / 100f
        edgeLineGrip?.layoutParams = LinearLayout.LayoutParams(
            (1.5f * density).toInt().coerceAtLeast(1),
            ((edgeHeightDp * 0.32f) * density).toInt()
        )
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action
        if (action == ACTION_STOP) {
            stopSelf()
            return START_NOT_STICKY
        }
        refreshView()
        return START_NOT_STICKY
    }

    private fun formatElapsed(elapsedMs: Long): String {
        val totalSeconds = (elapsedMs / 1000).toInt()
        val minutes = (totalSeconds % 3600) / 60
        val seconds = totalSeconds % 60
        val hours = totalSeconds / 3600
        return if (hours > 0) {
            String.format(Locale.ROOT, "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            String.format(Locale.ROOT, "%02d:%02d", minutes, seconds)
        }
    }

    private fun createFloatingView() {
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        val density = resources.displayMetrics.density

        val layoutType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            layoutType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            x = (20 * density).toInt()
            y = (140 * density).toInt()
        }
        windowLayoutParams = params

        // Root container holds the Edge Line Dock, the Medium Circle, and the expandable Apple HIG Card
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.START
        }

        // -------------------------------------------------------------
        // 0. Slim Vertical Edge Line Dock (Hidden until "Hide" tapped)
        // -------------------------------------------------------------
        val flutterPrefsInit = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val edgeWidthDp = readFlutterNumber(flutterPrefsInit, "flutter.floating_edge_width_dp", 5f).coerceIn(3f, 12f)
        val edgeHeightDp = readFlutterNumber(flutterPrefsInit, "flutter.floating_edge_height_dp", 68f).coerceIn(40f, 120f)
        val edgeOpacityPct = readFlutterNumber(flutterPrefsInit, "flutter.floating_edge_opacity", 85f).coerceIn(35f, 100f)
        val edgeTouchWidth = (32 * density).toInt()
        val edgeBarWidth = (edgeWidthDp * density).toInt()
        val edgeLineHeight = (edgeHeightDp * density).toInt()
        val circleSize = getBubbleDiameterPx(density)

        edgeLineTouchWrapper = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL or Gravity.END
            layoutParams = LinearLayout.LayoutParams(edgeTouchWidth, edgeLineHeight)
            visibility = View.GONE
            isClickable = true
            isFocusable = true
        }

        edgeLineBg = GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            setColor(Color.parseColor("#E6121418"))
            setStroke((1.2 * density).toInt(), Color.parseColor("#4DFFFFFF"))
        }

        edgeLineBar = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(edgeBarWidth, ViewGroup.LayoutParams.MATCH_PARENT)
            background = edgeLineBg
            alpha = edgeOpacityPct / 100f
            elevation = 10 * density
        }

        edgeLineGrip = View(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                (1.5 * density).toInt(),
                (22 * density).toInt()
            )
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#80FFFFFF"))
                cornerRadius = 2 * density
            }
        }
        edgeLineBar?.addView(edgeLineGrip)
        edgeLineTouchWrapper?.addView(edgeLineBar)
        root.addView(edgeLineTouchWrapper)

        var edgeStartX = 0f
        var edgeStartY = 0f
        var isDraggingEdge = false

        edgeLineTouchWrapper?.setOnTouchListener { v, event ->
            val p = windowLayoutParams ?: return@setOnTouchListener false
            val screenWidth = resources.displayMetrics.widthPixels
            val screenHeight = resources.displayMetrics.heightPixels

            when (event.action) {
                MotionEvent.ACTION_DOWN -> {
                    edgeStartX = event.rawX
                    edgeStartY = event.rawY
                    isDraggingEdge = false
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    val deltaX = event.rawX - edgeStartX
                    val deltaY = event.rawY - edgeStartY
                    val isSwipingInward = if (dockSide == DockSide.RIGHT) {
                        deltaX < -(12 * density)
                    } else {
                        deltaX > (12 * density)
                    }

                    if (isSwipingInward && !isDraggingEdge) {
                        isDraggingEdge = true
                        v.performHapticFeedback(android.view.HapticFeedbackConstants.KEYBOARD_TAP)
                        undockToCircle(animate = false)
                        p.x = (event.rawX - circleSize / 2).toInt().coerceIn(0, screenWidth - circleSize)
                        p.y = (event.rawY - circleSize / 2).toInt().coerceIn(0, screenHeight - circleSize)
                        windowManager?.updateViewLayout(floatingView, p)
                    } else if (isDraggingEdge) {
                        p.x = (event.rawX - circleSize / 2).toInt().coerceIn(0, screenWidth - circleSize)
                        p.y = (event.rawY - circleSize / 2).toInt().coerceIn(0, screenHeight - circleSize)
                        windowManager?.updateViewLayout(floatingView, p)
                    }
                    true
                }
                MotionEvent.ACTION_UP -> {
                    if (isDraggingEdge) {
                        isDraggingEdge = false
                        val currentBubbleWidth = (circleContainer?.width ?: circleSize).coerceAtLeast(circleSize)
                        val targetX = NkBubblePhysics.computeEdgeSnapX(
                            currentX = p.x.toFloat(),
                            screenWidth = screenWidth,
                            bubbleWidth = currentBubbleWidth,
                            edgeMarginPx = (12 * density).toInt()
                        )
                        NkBubblePhysics.animateSnapToEdge(p.x.toFloat(), targetX) { newX ->
                            if (floatingView?.isAttachedToWindow == true) {
                                p.x = newX.toInt()
                                windowManager?.updateViewLayout(floatingView, p)
                            }
                        }
                    } else {
                        val dx = Math.abs(event.rawX - edgeStartX)
                        val dy = Math.abs(event.rawY - edgeStartY)
                        if (dx < 16 && dy < 16) {
                            v.performHapticFeedback(android.view.HapticFeedbackConstants.KEYBOARD_TAP)
                            undockToCircle(animate = true)
                        }
                    }
                    true
                }
                else -> false
            }
        }

        // -------------------------------------------------------------
        // 1. Dynamic Island-Style Glass Orb / Compact Pill
        // -------------------------------------------------------------
        circleBg = GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            cornerRadius = 999f * density
            setColor(Color.parseColor("#E6101216"))
            setStroke((1.5 * density).toInt(), Color.parseColor("#33FFFFFF"))
        }

        circleContainer = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(circleSize, circleSize)
            background = circleBg
            elevation = 14 * density
            isClickable = true
            isFocusable = true
        }

        // Crisp vector NoteKar icon (shown in idle orb)
        circleIconView = ImageView(this).apply {
            setImageResource(R.drawable.ic_bubble_notekar)
            val iconDim = (circleSize * 0.42f).toInt()
            layoutParams = LinearLayout.LayoutParams(iconDim, iconDim)
        }
        circleContainer?.addView(circleIconView)

        // Pulsing status dot
        val dotDim = (7 * density).toInt()
        circleStatusDot = View(this).apply {
            layoutParams = LinearLayout.LayoutParams(dotDim, dotDim).apply {
                marginStart = (4 * density).toInt()
                marginEnd = (6 * density).toInt()
            }
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.parseColor("#FF30D158"))
            }
        }
        circleContainer?.addView(circleStatusDot)

        // Live chronometer readout inside pill (shown when active)
        circleChronometer = Chronometer(this).apply {
            setTextColor(Color.WHITE)
            textSize = 13f
            typeface = Typeface.MONOSPACE
            gravity = Gravity.CENTER
            visibility = View.GONE
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }
        circleContainer?.addView(circleChronometer)

        // Static time readout inside pill (shown when paused)
        circleTimeText = TextView(this).apply {
            setTextColor(Color.parseColor("#FFFF9F0A"))
            textSize = 13f
            typeface = Typeface.MONOSPACE
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
            visibility = View.GONE
        }
        circleContainer?.addView(circleTimeText)

        // Subtle mode tag inside pill (optional compact label)
        circleSubText = TextView(this).apply {
            setTextColor(Color.parseColor("#B3FFFFFF"))
            textSize = 9.5f
            typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
            gravity = Gravity.CENTER
            visibility = View.GONE
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            ).apply {
                marginStart = (6 * density).toInt()
            }
        }
        circleContainer?.addView(circleSubText)

        root.addView(circleContainer)

        // -------------------------------------------------------------
        // 2. Separate Elegant Apple HIG Floating Card
        // -------------------------------------------------------------
        val cardWidth = (270 * density).toInt()
        cardContainer = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            visibility = View.GONE
            layoutParams = LinearLayout.LayoutParams(
                cardWidth,
                ViewGroup.LayoutParams.WRAP_CONTENT
            ).apply {
                topMargin = (10 * density).toInt()
            }
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#F516171A"))
                cornerRadius = 22 * density
                setStroke((1 * density).toInt(), Color.parseColor("#26FFFFFF"))
            }
            elevation = 18 * density
            val pad = (16 * density).toInt()
            setPadding(pad, pad, pad, pad)
        }

        // Header: Category Pill Badge + Target/Goal Pill + Close Button
        val cardHeader = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        cardCategoryBadge = TextView(this).apply {
            textSize = 10f
            setTextColor(Color.parseColor("#FF64D2FF"))
            typeface = Typeface.create("sans-serif", Typeface.BOLD)
            val padH = (8 * density).toInt()
            val padV = (3 * density).toInt()
            setPadding(padH, padV, padH, padV)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#2664D2FF"))
                cornerRadius = 7 * density
            }
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            ).apply {
                marginEnd = (6 * density).toInt()
            }
        }
        cardHeader.addView(cardCategoryBadge)

        cardGoalBadge = TextView(this).apply {
            textSize = 9.5f
            setTextColor(Color.parseColor("#B3FFFFFF"))
            typeface = Typeface.create("sans-serif", Typeface.NORMAL)
            val padH = (7 * density).toInt()
            val padV = (3 * density).toInt()
            setPadding(padH, padV, padH, padV)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#1FFFFFFF"))
                cornerRadius = 7 * density
            }
            text = "🎯 Sovereign"
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }
        cardHeader.addView(cardGoalBadge)

        val headerSpacer = View(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, 1, 1f)
        }
        cardHeader.addView(headerSpacer)

        val btnCloseCard = TextView(this).apply {
            text = "✕"
            textSize = 11.5f
            setTextColor(Color.parseColor("#99FFFFFF"))
            gravity = Gravity.CENTER
            val closeSize = (24 * density).toInt()
            layoutParams = LinearLayout.LayoutParams(closeSize, closeSize)
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.parseColor("#1FFFFFFF"))
            }
            setOnClickListener {
                isExpanded = false
                cardContainer?.visibility = View.GONE
                val screenWidth = resources.displayMetrics.widthPixels
                if (params.x + cardWidth / 2 >= screenWidth / 2) {
                    params.x = screenWidth - circleSize - (12 * density).toInt()
                }
                windowManager?.updateViewLayout(floatingView, params)
            }
        }
        cardHeader.addView(btnCloseCard)

        cardContainer?.addView(cardHeader)

        // Large Timer Readout Hero
        val heroTimerContainer = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            ).apply {
                topMargin = (14 * density).toInt()
                bottomMargin = (12 * density).toInt()
            }
        }

        cardChronometer = Chronometer(this).apply {
            setTextColor(Color.WHITE)
            textSize = 25f
            typeface = Typeface.MONOSPACE
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }
        heroTimerContainer.addView(cardChronometer)

        cardStaticTime = TextView(this).apply {
            setTextColor(Color.WHITE)
            textSize = 24f
            typeface = Typeface.MONOSPACE
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
            visibility = View.GONE
        }
        heroTimerContainer.addView(cardStaticTime)

        cardStatusLabel = TextView(this).apply {
            textSize = 10.5f
            typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
            setTextColor(Color.parseColor("#FF30D158"))
            gravity = Gravity.CENTER
            text = "ACTIVE SESSION"
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            ).apply {
                topMargin = (3 * density).toInt()
            }
        }
        heroTimerContainer.addView(cardStatusLabel)

        cardContainer?.addView(heroTimerContainer)

        // Apple HIG Hairline Divider
        val divider1 = View(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                (0.8 * density).toInt()
            ).apply {
                bottomMargin = (10 * density).toInt()
            }
            setBackgroundColor(Color.parseColor("#1FFFFFFF"))
        }
        cardContainer?.addView(divider1)

        // Mode Switcher (Single / Two-Way Pill)
        cardModeToggle = TextView(this).apply {
            textSize = 11f
            typeface = Typeface.create("sans-serif", Typeface.BOLD)
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            val padH = (12 * density).toInt()
            val padV = (7 * density).toInt()
            setPadding(padH, padV, padH, padV)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#1FFFFFFF"))
                cornerRadius = 14 * density
                setStroke((0.8 * density).toInt(), Color.parseColor("#26FFFFFF"))
            }
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = (10 * density).toInt()
            }
            setOnClickListener {
                val flutterPrefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                val widgetPrefs = getSharedPreferences(NoteKarWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
                val currentMode = widgetPrefs.getString(NoteKarWidgetProvider.KEY_MODE, null)
                    ?: flutterPrefs.getString("flutter.m-mode", "two-way") ?: "two-way"
                val newMode = if (currentMode == "two-way") "single" else "two-way"
                flutterPrefs.edit().putString("flutter.m-mode", newMode).apply()
                widgetPrefs.edit().putString(NoteKarWidgetProvider.KEY_MODE, newMode).apply()
                NoteKarWidgetProvider.updateAllWidgets(this@FloatingTimerService)
                refreshView()
            }
        }
        cardContainer?.addView(cardModeToggle)

        // Goals / Target Selector Strip
        cardGoalsScroll = HorizontalScrollView(this).apply {
            isHorizontalScrollBarEnabled = false
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = (12 * density).toInt()
            }
        }
        cardGoalsRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        cardGoalsScroll?.addView(cardGoalsRow)
        cardContainer?.addView(cardGoalsScroll)

        // Primary Action Button (Idle: Start / Quick Log)
        cardPrimaryAction = TextView(this).apply {
            textSize = 12.5f
            typeface = Typeface.create("sans-serif", Typeface.BOLD)
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            val padH = (14 * density).toInt()
            val padV = (10 * density).toInt()
            setPadding(padH, padV, padH, padV)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#FF30D158"))
                cornerRadius = 14 * density
            }
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = (10 * density).toInt()
            }
            setOnClickListener {
                val prefs = getSharedPreferences(NoteKarWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
                val flutterPrefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                val currentMode = prefs.getString(NoteKarWidgetProvider.KEY_MODE, null)
                    ?: flutterPrefs.getString("flutter.m-mode", "two-way") ?: "two-way"
                val actionType = if (currentMode == "two-way") "in" else "single"
                NoteKarWidgetProvider.performBackgroundLog(
                    this@FloatingTimerService,
                    actionType,
                    note = "",
                    goalId = selectedGoalId
                )
                refreshView()
            }
        }
        cardContainer?.addView(cardPrimaryAction)

        // Active Session Actions: Row of [Pause/Resume] and [Stop & Save (OUT)]
        cardActiveActionRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            visibility = View.GONE
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = (10 * density).toInt()
            }
        }

        cardPauseResumeAction = TextView(this).apply {
            textSize = 12f
            typeface = Typeface.create("sans-serif", Typeface.BOLD)
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            val padH = (12 * density).toInt()
            val padV = (9 * density).toInt()
            setPadding(padH, padV, padH, padV)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#26FFFFFF"))
                cornerRadius = 14 * density
            }
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f).apply {
                marginEnd = (6 * density).toInt()
            }
            setOnClickListener {
                NoteKarWidgetProvider.togglePauseResume(this@FloatingTimerService)
                refreshView()
            }
        }
        cardActiveActionRow?.addView(cardPauseResumeAction)

        cardOutAction = TextView(this).apply {
            text = "■ Stop & Save (OUT)"
            textSize = 12f
            typeface = Typeface.create("sans-serif", Typeface.BOLD)
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            val padH = (12 * density).toInt()
            val padV = (9 * density).toInt()
            setPadding(padH, padV, padH, padV)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#FFFF3B30"))
                cornerRadius = 14 * density
            }
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1.4f)
            setOnClickListener {
                NoteKarWidgetProvider.performBackgroundLog(
                    this@FloatingTimerService,
                    "out",
                    note = "",
                    goalId = selectedGoalId
                )
                refreshView()
            }
        }
        cardActiveActionRow?.addView(cardOutAction)

        cardContainer?.addView(cardActiveActionRow)

        // Footer Actions Row (✎ Note, ↗ App, ✕ Off)
        val footerRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        val btnQuickNote = TextView(this).apply {
            text = "✎ Quick Note"
            textSize = 11f
            typeface = Typeface.create("sans-serif", Typeface.BOLD)
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            val padH = (10 * density).toInt()
            val padV = (7 * density).toInt()
            setPadding(padH, padV, padH, padV)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#1FFFFFFF"))
                cornerRadius = 12 * density
            }
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1.2f).apply {
                marginEnd = (5 * density).toInt()
            }
            setOnClickListener {
                val intent = Intent(this@FloatingTimerService, QuickNoteActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }
                startActivity(intent)
            }
        }
        footerRow.addView(btnQuickNote)

        val btnOpenApp = TextView(this).apply {
            text = "↗ App"
            textSize = 11f
            typeface = Typeface.create("sans-serif", Typeface.BOLD)
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            val padH = (10 * density).toInt()
            val padV = (7 * density).toInt()
            setPadding(padH, padV, padH, padV)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#1FFFFFFF"))
                cornerRadius = 12 * density
            }
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 0.9f).apply {
                marginEnd = (5 * density).toInt()
            }
            setOnClickListener {
                val launchIntent = packageManager.getLaunchIntentForPackage(packageName)?.apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED
                }
                if (launchIntent != null) {
                    startActivity(launchIntent)
                }
            }
        }
        footerRow.addView(btnOpenApp)

        val btnCloseOverlay = TextView(this).apply {
            text = "✕ Hide"
            textSize = 11f
            typeface = Typeface.create("sans-serif", Typeface.BOLD)
            setTextColor(Color.parseColor("#80FFFFFF"))
            gravity = Gravity.CENTER
            val padH = (10 * density).toInt()
            val padV = (7 * density).toInt()
            setPadding(padH, padV, padH, padV)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#14FFFFFF"))
                cornerRadius = 12 * density
            }
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 0.9f)
            setOnClickListener { v ->
                v.performHapticFeedback(android.view.HapticFeedbackConstants.KEYBOARD_TAP)
                dockToEdgeLine(animate = true)
            }
        }
        footerRow.addView(btnCloseOverlay)

        cardContainer?.addView(footerRow)

        root.addView(cardContainer)

        // -------------------------------------------------------------
        // Touch Listener on Medium Circle: Dragging + Tap to Expand Card
        // -------------------------------------------------------------
        var initialX = 0
        var initialY = 0
        var initialTouchX = 0f
        var initialTouchY = 0f
        var isDraggingCircle = false
        var lastTapTime = 0L

        circleContainer?.setOnTouchListener { v, event ->
            when (event.action) {
                MotionEvent.ACTION_DOWN -> {
                    initialX = params.x
                    initialY = params.y
                    initialTouchX = event.rawX
                    initialTouchY = event.rawY
                    isDraggingCircle = false
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    val moveDistance = Math.hypot(
                        (event.rawX - initialTouchX).toDouble(),
                        (event.rawY - initialTouchY).toDouble()
                    )
                    if (moveDistance > 14 * density) {
                        isDraggingCircle = true
                        if (dismissTargetWrapper == null && !isExpanded) {
                            showDismissTarget()
                        }
                    }

                    params.x = initialX + (event.rawX - initialTouchX).toInt()
                    params.y = initialY + (event.rawY - initialTouchY).toInt()
                    windowManager?.updateViewLayout(floatingView, params)

                    if (isDraggingCircle && dismissTargetWrapper != null) {
                        val screenWidth = resources.displayMetrics.widthPixels
                        val screenHeight = resources.displayMetrics.heightPixels
                        val targetCenterX = screenWidth / 2f
                        val targetCenterY = screenHeight - (42 + 32) * density
                        val dist = Math.hypot(
                            (event.rawX - targetCenterX).toDouble(),
                            (event.rawY - targetCenterY).toDouble()
                        )
                        val isNearTarget = dist < 75 * density
                        if (isNearTarget != isOverDismissTarget) {
                            v.performHapticFeedback(android.view.HapticFeedbackConstants.KEYBOARD_TAP)
                        }
                        updateDismissTargetHover(isNearTarget)
                    }
                    true
                }
                MotionEvent.ACTION_CANCEL -> {
                    hideDismissTarget()
                    true
                }
                MotionEvent.ACTION_UP -> {
                    val wasOverDismiss = isOverDismissTarget
                    hideDismissTarget()

                    if (wasOverDismiss) {
                        v.performHapticFeedback(android.view.HapticFeedbackConstants.KEYBOARD_TAP)
                        val flutterPrefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                        flutterPrefs.edit().putBoolean("flutter.floating_timer_enabled", false).apply()
                        circleContainer?.animate()
                            ?.scaleX(0f)?.scaleY(0f)?.alpha(0f)
                            ?.setDuration(180)
                            ?.withEndAction {
                                stopSelf()
                                MainActivity.updatePersistentControlPanel(this@FloatingTimerService)
                                FloatingBubbleTileService.requestTileUpdate(this@FloatingTimerService)
                            }?.start()
                        return@setOnTouchListener true
                    }

                    val dx = Math.abs(event.rawX - initialTouchX)
                    val dy = Math.abs(event.rawY - initialTouchY)
                    if (dx < 12 && dy < 12) {
                        val now = System.currentTimeMillis()
                        val flutterPrefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)

                        if (now - lastTapTime < 300) {
                            // Double tap detected
                            pendingSingleTap?.let { tapHandler.removeCallbacks(it) }
                            lastTapTime = 0L
                            v.performHapticFeedback(android.view.HapticFeedbackConstants.KEYBOARD_TAP)

                            val doubleTapAction = flutterPrefs.getString("flutter.floating_double_tap_action", "quick_menu") ?: "quick_menu"
                            if (doubleTapAction == "quick_menu") {
                                val intent = Intent(this@FloatingTimerService, QuickNoteActivity::class.java).apply {
                                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                                }
                                startActivity(intent)
                            } else {
                                isExpanded = !isExpanded
                                cardContainer?.visibility = if (isExpanded) View.VISIBLE else View.GONE
                                val screenWidth = resources.displayMetrics.widthPixels
                                val screenHeight = resources.displayMetrics.heightPixels
                                val approxCardHeight = (320 * density).toInt()
                                if (isExpanded) {
                                    if (params.x + cardWidth > screenWidth - (12 * density).toInt()) {
                                        params.x = (screenWidth - cardWidth - (12 * density).toInt()).coerceAtLeast((12 * density).toInt())
                                    }
                                    if (params.y + approxCardHeight > screenHeight - (20 * density).toInt()) {
                                        params.y = (screenHeight - approxCardHeight - (20 * density).toInt()).coerceAtLeast((40 * density).toInt())
                                    }
                                } else {
                                    if (params.x + cardWidth / 2 >= screenWidth / 2) {
                                        params.x = screenWidth - circleSize - (12 * density).toInt()
                                    }
                                }
                                windowManager?.updateViewLayout(floatingView, params)
                            }
                        } else {
                            // Possible single tap — respect flutter.floating_single_tap_action
                            lastTapTime = now
                            pendingSingleTap = Runnable {
                                v.performHapticFeedback(android.view.HapticFeedbackConstants.KEYBOARD_TAP)
                                val singleTapAction = flutterPrefs.getString(
                                    "flutter.floating_single_tap_action",
                                    "expand"
                                ) ?: "expand"
                                when (singleTapAction) {
                                    "quick_note", "quick_menu" -> {
                                        val intent = Intent(this@FloatingTimerService, QuickNoteActivity::class.java).apply {
                                            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                                        }
                                        startActivity(intent)
                                    }
                                    "capture_alive" -> {
                                        val intent = Intent(this@FloatingTimerService, CaptureAliveActivity::class.java).apply {
                                            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                                        }
                                        startActivity(intent)
                                    }
                                    "open_app" -> {
                                        val intent = Intent(this@FloatingTimerService, MainActivity::class.java).apply {
                                            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                                        }
                                        startActivity(intent)
                                    }
                                    "toggle_session" -> {
                                        val p = getSharedPreferences(NoteKarWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
                                        val m = p.getString(NoteKarWidgetProvider.KEY_MODE, "two-way") ?: "two-way"
                                        val nextAct = p.getString(NoteKarWidgetProvider.KEY_NEXT_ACTION, "in") ?: "in"
                                        val logType = if (m == "two-way") nextAct else "single"
                                        NoteKarWidgetProvider.performBackgroundLog(applicationContext, type = logType, note = "")
                                        refreshView()
                                    }
                                    else -> {
                                        isExpanded = !isExpanded
                                        cardContainer?.visibility = if (isExpanded) View.VISIBLE else View.GONE
                                        val screenWidth = resources.displayMetrics.widthPixels
                                        val screenHeight = resources.displayMetrics.heightPixels
                                        val approxCardHeight = (320 * density).toInt()
                                        if (isExpanded) {
                                            if (params.x + cardWidth > screenWidth - (12 * density).toInt()) {
                                                params.x = (screenWidth - cardWidth - (12 * density).toInt()).coerceAtLeast((12 * density).toInt())
                                            }
                                            if (params.y + approxCardHeight > screenHeight - (20 * density).toInt()) {
                                                params.y = (screenHeight - approxCardHeight - (20 * density).toInt()).coerceAtLeast((40 * density).toInt())
                                            }
                                        } else {
                                            val curW = (circleContainer?.width ?: circleSize).coerceAtLeast(circleSize)
                                            if (params.x + cardWidth / 2 >= screenWidth / 2) {
                                                params.x = screenWidth - curW - (12 * density).toInt()
                                            }
                                        }
                                        windowManager?.updateViewLayout(floatingView, params)
                                    }
                                }
                            }
                            pendingSingleTap?.let { tapHandler.postDelayed(it, 240) }
                        }
                    } else {
                        // Magnetic edge snapping with overshoot spring physics
                        val screenWidth = resources.displayMetrics.widthPixels
                        val curW = (circleContainer?.width ?: circleSize).coerceAtLeast(circleSize)
                        val currentWidth = if (isExpanded) cardWidth else curW
                        val targetX = NkBubblePhysics.computeEdgeSnapX(
                            currentX = params.x.toFloat(),
                            screenWidth = screenWidth,
                            bubbleWidth = currentWidth,
                            edgeMarginPx = (12 * density).toInt()
                        )
                        NkBubblePhysics.animateSnapToEdge(params.x.toFloat(), targetX) { newX ->
                            if (floatingView?.isAttachedToWindow == true) {
                                params.x = newX.toInt()
                                windowManager?.updateViewLayout(floatingView, params)
                            }
                        }
                    }
                    true
                }
                else -> false
            }
        }

        floatingView = root
        try {
            windowManager?.addView(floatingView, params)
        } catch (_: Exception) {
            stopSelf()
            return
        }

        val flutterPrefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val wasDocked = flutterPrefs.getBoolean("flutter.floating_timer_docked", false)
        if (wasDocked) {
            dockToEdgeLine(animate = false)
        }

        updateVisibilityForAppState()
    }

    private fun showDismissTarget() {
        if (dismissTargetWrapper != null) return
        val wm = windowManager ?: return
        val density = resources.displayMetrics.density

        val layoutType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val targetParams = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            layoutType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL
            y = (42 * density).toInt()
        }

        val wrapper = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        val circleSize = (64 * density).toInt()
        val circle = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(circleSize, circleSize)
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.parseColor("#E618191D"))
                setStroke((1.5 * density).toInt(), Color.parseColor("#33FFFFFF"))
            }
            elevation = 18 * density
        }

        val icon = TextView(this).apply {
            text = "✕"
            textSize = 20f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
        }
        circle.addView(icon)

        val label = TextView(this).apply {
            text = "Drag here to hide"
            textSize = 10f
            typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
            setTextColor(Color.parseColor("#99FFFFFF"))
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            ).apply {
                topMargin = (5 * density).toInt()
            }
        }

        wrapper.addView(circle)
        wrapper.addView(label)

        wrapper.alpha = 0f
        wrapper.scaleX = 0.7f
        wrapper.scaleY = 0.7f
        wrapper.animate()
            .alpha(1f)
            .scaleX(1f)
            .scaleY(1f)
            .setDuration(180)
            .setInterpolator(OvershootInterpolator(1.2f))
            .start()

        dismissTargetWrapper = wrapper
        dismissTargetCircle = circle
        dismissTargetIcon = icon
        dismissTargetLabel = label
        isOverDismissTarget = false

        try {
            wm.addView(wrapper, targetParams)
        } catch (_: Exception) {}
    }

    private fun updateDismissTargetHover(isHovered: Boolean) {
        if (isOverDismissTarget == isHovered) return
        isOverDismissTarget = isHovered
        val density = resources.displayMetrics.density

        if (isHovered) {
            dismissTargetCircle?.let { c ->
                c.background = GradientDrawable().apply {
                    shape = GradientDrawable.OVAL
                    setColor(Color.parseColor("#E6FF3B30"))
                    setStroke((2 * density).toInt(), Color.WHITE)
                }
                c.animate().scaleX(1.22f).scaleY(1.22f).setDuration(140).start()
            }
            dismissTargetLabel?.text = "Release to dismiss"
            dismissTargetLabel?.setTextColor(Color.parseColor("#FFFF6961"))
            circleContainer?.animate()?.scaleX(0.72f)?.scaleY(0.72f)?.alpha(0.85f)?.setDuration(120)?.start()
        } else {
            dismissTargetCircle?.let { c ->
                c.background = GradientDrawable().apply {
                    shape = GradientDrawable.OVAL
                    setColor(Color.parseColor("#E618191D"))
                    setStroke((1.5 * density).toInt(), Color.parseColor("#33FFFFFF"))
                }
                c.animate().scaleX(1.0f).scaleY(1.0f).setDuration(140).start()
            }
            dismissTargetLabel?.text = "Drag here to hide"
            dismissTargetLabel?.setTextColor(Color.parseColor("#99FFFFFF"))
            circleContainer?.animate()?.scaleX(1.0f)?.scaleY(1.0f)?.alpha(1.0f)?.setDuration(120)?.start()
        }
    }

    private fun hideDismissTarget() {
        val wrapper = dismissTargetWrapper ?: return
        dismissTargetWrapper = null
        dismissTargetCircle = null
        dismissTargetIcon = null
        dismissTargetLabel = null
        isOverDismissTarget = false

        try {
            wrapper.animate()
                .alpha(0f)
                .scaleX(0.7f)
                .scaleY(0.7f)
                .setDuration(150)
                .withEndAction {
                    try {
                        windowManager?.removeView(wrapper)
                    } catch (_: Exception) {}
                }
                .start()
        } catch (_: Exception) {
            try {
                windowManager?.removeView(wrapper)
            } catch (_: Exception) {}
        }
    }

    private fun updateDockSide(side: DockSide) {
        dockSide = side
        val density = resources.displayMetrics.density
        val r = 8 * density
        val radii = if (side == DockSide.RIGHT) {
            floatArrayOf(r, r, 0f, 0f, 0f, 0f, r, r)
        } else {
            floatArrayOf(0f, 0f, r, r, r, r, 0f, 0f)
        }
        edgeLineBg?.cornerRadii = radii
        edgeLineTouchWrapper?.gravity = if (side == DockSide.RIGHT) {
            Gravity.CENTER_VERTICAL or Gravity.END
        } else {
            Gravity.CENTER_VERTICAL or Gravity.START
        }
    }

    fun dockToEdgeLine(animate: Boolean = true) {
        val params = windowLayoutParams ?: return
        val screenWidth = resources.displayMetrics.widthPixels
        val density = resources.displayMetrics.density
        val edgeTouchWidth = (32 * density).toInt()
        val circleSize = getBubbleDiameterPx(density)

        isExpanded = false
        cardContainer?.visibility = View.GONE
        circleContainer?.visibility = View.GONE

        val side = if (params.x + circleSize / 2 < screenWidth / 2) DockSide.LEFT else DockSide.RIGHT
        updateDockSide(side)

        val targetX = if (side == DockSide.LEFT) 0 else screenWidth - edgeTouchWidth

        isDocked = true
        val flutterPrefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        flutterPrefs.edit().putBoolean("flutter.floating_timer_docked", true).apply()

        edgeLineTouchWrapper?.visibility = View.VISIBLE

        if (animate) {
            NkBubblePhysics.animateSnapToEdge(params.x.toFloat(), targetX.toFloat()) { newX ->
                if (floatingView?.isAttachedToWindow == true) {
                    params.x = newX.toInt()
                    windowManager?.updateViewLayout(floatingView, params)
                }
            }
        } else {
            params.x = targetX
            windowManager?.updateViewLayout(floatingView, params)
        }
    }

    fun undockToCircle(animate: Boolean = true) {
        val params = windowLayoutParams ?: return
        val screenWidth = resources.displayMetrics.widthPixels
        val density = resources.displayMetrics.density
        val circleSize = getBubbleDiameterPx(density)

        isDocked = false
        val flutterPrefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        flutterPrefs.edit().putBoolean("flutter.floating_timer_docked", false).apply()

        edgeLineTouchWrapper?.visibility = View.GONE
        circleContainer?.visibility = View.VISIBLE

        val targetX = if (dockSide == DockSide.LEFT) {
            (12 * density).toInt()
        } else {
            (screenWidth - circleSize - (12 * density).toInt()).coerceAtLeast((12 * density).toInt())
        }

        if (animate) {
            undockAnimator?.cancel()
            undockAnimator = android.animation.ValueAnimator.ofInt(params.x, targetX).apply {
                duration = 220
                interpolator = OvershootInterpolator(1.2f)
                addUpdateListener { va ->
                    if (floatingView?.isAttachedToWindow == true) {
                        params.x = va.animatedValue as Int
                        windowManager?.updateViewLayout(floatingView, params)
                    }
                }
                start()
            }
        } else {
            params.x = targetX
            windowManager?.updateViewLayout(floatingView, params)
        }
        refreshView()
    }

    fun updateVisibilityForAppState() {
        val root = floatingView ?: return
        if (isAppInForeground) {
            root.visibility = View.GONE
            circleChronometer?.stop()
            cardChronometer?.stop()
        } else {
            val flutterPrefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val enabled = flutterPrefs.getBoolean("flutter.floating_timer_enabled", false)
            if (enabled) {
                root.visibility = View.VISIBLE
                refreshView()
            } else {
                root.visibility = View.GONE
                circleChronometer?.stop()
                cardChronometer?.stop()
            }
        }
    }

    private fun rebuildGoalChips(density: Float) {
        val row = cardGoalsRow ?: return
        row.removeAllViews()

        val flutterPrefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val goalsList = mutableListOf<Triple<String, String, String>>() // id, title, category
        val rawGoals = flutterPrefs.getString("flutter.notekar_goals_list_v1", null)
        if (rawGoals != null && rawGoals.startsWith("[")) {
            try {
                val arr = JSONArray(rawGoals)
                for (i in 0 until arr.length()) {
                    val g = arr.optJSONObject(i)
                    if (g != null && !g.optBoolean("isArchived", false)) {
                        val gId = g.optString("id", "")
                        val gTitle = g.optString("title", "").trim()
                        val gCat = g.optString("category", "").trim()
                        if (gTitle.isNotEmpty()) {
                            goalsList.add(Triple(gId, gTitle, gCat))
                        }
                    }
                }
            } catch (_: Exception) {}
        }

        if (goalsList.isEmpty()) {
            cardGoalsScroll?.visibility = View.GONE
            cardGoalBadge?.text = "🎯 Sovereign"
            return
        }

        cardGoalsScroll?.visibility = View.VISIBLE

        // "No Goal" chip
        val noGoalChip = TextView(this).apply {
            text = "No Target"
            textSize = 10f
            typeface = Typeface.create("sans-serif", Typeface.BOLD)
            val isSelected = selectedGoalId == null
            setTextColor(if (isSelected) Color.WHITE else Color.parseColor("#80FFFFFF"))
            val padH = (9 * density).toInt()
            val padV = (4 * density).toInt()
            setPadding(padH, padV, padH, padV)
            background = GradientDrawable().apply {
                setColor(if (isSelected) Color.parseColor("#40FFFFFF") else Color.parseColor("#14FFFFFF"))
                cornerRadius = 8 * density
            }
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            ).apply {
                marginEnd = (5 * density).toInt()
            }
            setOnClickListener {
                selectedGoalId = null
                selectedGoalTitle = null
                cardGoalBadge?.text = "🎯 Sovereign"
                rebuildGoalChips(density)
            }
        }
        row.addView(noGoalChip)

        for (goal in goalsList) {
            val (gId, gTitle, _) = goal
            val isSelected = selectedGoalId == gId
            val chip = TextView(this).apply {
                text = "🎯 $gTitle"
                textSize = 10f
                typeface = Typeface.create("sans-serif", Typeface.BOLD)
                setTextColor(if (isSelected) Color.WHITE else Color.parseColor("#B364D2FF"))
                val padH = (9 * density).toInt()
                val padV = (4 * density).toInt()
                setPadding(padH, padV, padH, padV)
                background = GradientDrawable().apply {
                    setColor(if (isSelected) Color.parseColor("#FF007AFF") else Color.parseColor("#26007AFF"))
                    cornerRadius = 8 * density
                }
                layoutParams = LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.WRAP_CONTENT,
                    ViewGroup.LayoutParams.WRAP_CONTENT
                ).apply {
                    marginEnd = (5 * density).toInt()
                }
                setOnClickListener {
                    selectedGoalId = gId
                    selectedGoalTitle = gTitle
                    cardGoalBadge?.text = "🎯 $gTitle"
                    rebuildGoalChips(density)
                }
            }
            row.addView(chip)
        }

        if (selectedGoalTitle != null) {
            cardGoalBadge?.text = "🎯 $selectedGoalTitle"
        }
    }

    fun refreshView() {
        val density = resources.displayMetrics.density
        applyEdgeAndBubblePreferences(density)
        val orbSize = getBubbleDiameterPx(density)

        val prefs = getSharedPreferences(NoteKarWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
        val flutterPrefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val mode = prefs.getString(NoteKarWidgetProvider.KEY_MODE, null)
            ?: flutterPrefs.getString("flutter.m-mode", "two-way") ?: "two-way"
        val nextAction = prefs.getString(NoteKarWidgetProvider.KEY_NEXT_ACTION, null)
            ?: flutterPrefs.getString("flutter.m-inout", "in") ?: "in"
        var lastTimestamp = prefs.getLong(NoteKarWidgetProvider.KEY_LAST_TIMESTAMP, 0L)
        if (lastTimestamp <= 0L) {
            lastTimestamp = flutterPrefs.getLong("flutter.m-ses", 0L)
        }
        val activeCategory = prefs.getString(NoteKarWidgetProvider.KEY_ACTIVE_CATEGORY, null)
            ?: flutterPrefs.getString("flutter.active_category", "Work") ?: "Work"
        val isPaused = prefs.getBoolean(NoteKarWidgetProvider.KEY_IS_PAUSED, false) ||
                flutterPrefs.getBoolean("flutter.m-paused", false) ||
                flutterPrefs.getBoolean("flutter.is_paused", false)
        var pausedAt = prefs.getLong(NoteKarWidgetProvider.KEY_PAUSED_AT, 0L)
        if (pausedAt <= 0L) {
            pausedAt = flutterPrefs.getLong("flutter.m-paused-at", flutterPrefs.getLong("flutter.paused_at", 0L))
        }

        val isCurrentlyIn = mode == "two-way" && nextAction == "out"
        val isActive = isCurrentlyIn && lastTimestamp > 0L

        // Update Category Badges
        cardCategoryBadge?.text = activeCategory.uppercase(Locale.ROOT)
        rebuildGoalChips(density)

        // Mode switch label
        cardModeToggle?.text = if (mode == "two-way") "⇄ Two-Way Mode (IN / OUT)" else "⇄ Single Mode (Quick Log)"

        if (isActive) {
            val elapsed = if (isPaused && pausedAt > 0L && pausedAt >= lastTimestamp) {
                pausedAt - lastTimestamp
            } else if (lastTimestamp > 0L) {
                Math.max(0L, System.currentTimeMillis() - lastTimestamp)
            } else {
                0L
            }
            val base = SystemClock.elapsedRealtime() - elapsed

            if (isPaused) {
                // Dynamic Island Pill - Paused State (Amber)
                dotPulseAnimator?.cancel()
                circleStatusDot?.alpha = 1f
                (circleStatusDot?.background as? GradientDrawable)?.setColor(Color.parseColor("#FFFF9F0A"))
                (circleStatusDot?.layoutParams as? LinearLayout.LayoutParams)?.apply {
                    marginStart = 0
                    marginEnd = (6 * density).toInt()
                }
                circleStatusDot?.visibility = View.VISIBLE
                circleIconView?.visibility = View.GONE
                val pillHeight = (orbSize * 0.78f).toInt().coerceAtLeast((40 * density).toInt())
                circleContainer?.layoutParams = LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.WRAP_CONTENT,
                    pillHeight
                )
                circleContainer?.setPadding((14 * density).toInt(), 0, (14 * density).toInt(), 0)
                circleBg?.setColor(Color.parseColor("#EB18150A"))
                circleBg?.setStroke((1.5 * density).toInt(), Color.parseColor("#FFFF9F0A"))
                circleChronometer?.stop()
                circleChronometer?.visibility = View.GONE
                circleTimeText?.visibility = View.VISIBLE
                circleTimeText?.text = formatElapsed(elapsed)
                circleTimeText?.setTextColor(Color.parseColor("#FFFF9F0A"))
                circleSubText?.visibility = View.VISIBLE
                circleSubText?.text = "PAUSED"
                circleSubText?.setTextColor(Color.parseColor("#FFFF9F0A"))

                // Edge line styling - Paused (Amber)
                edgeLineBg?.setColor(Color.parseColor("#E618150A"))
                edgeLineBg?.setStroke((1.5 * density).toInt(), Color.parseColor("#FFFF9F0A"))
                updateDockSide(dockSide)
                edgeLineGrip?.setBackgroundColor(Color.parseColor("#CCFF9F0A"))

                // Card UI - Paused State
                cardChronometer?.stop()
                cardChronometer?.visibility = View.GONE
                cardStaticTime?.visibility = View.VISIBLE
                cardStaticTime?.text = formatElapsed(elapsed)
                cardStaticTime?.setTextColor(Color.parseColor("#FFFF9F0A"))
                cardStatusLabel?.text = "SESSION PAUSED"
                cardStatusLabel?.setTextColor(Color.parseColor("#FFFF9F0A"))
                cardPauseResumeAction?.text = "▶ Resume"
            } else {
                // Dynamic Island Pill - Active Running State (Emerald pulsing dot + live Chronometer)
                (circleStatusDot?.background as? GradientDrawable)?.setColor(Color.parseColor("#FF30D158"))
                (circleStatusDot?.layoutParams as? LinearLayout.LayoutParams)?.apply {
                    marginStart = 0
                    marginEnd = (6 * density).toInt()
                }
                circleStatusDot?.visibility = View.VISIBLE
                if (dotPulseAnimator == null) {
                    dotPulseAnimator = ObjectAnimator.ofPropertyValuesHolder(
                        circleStatusDot,
                        PropertyValuesHolder.ofFloat(View.ALPHA, 1f, 0.3f)
                    ).apply {
                        duration = 900L
                        repeatMode = ValueAnimator.REVERSE
                        repeatCount = ValueAnimator.INFINITE
                    }
                }
                if (dotPulseAnimator?.isRunning != true) {
                    dotPulseAnimator?.start()
                }
                circleIconView?.visibility = View.GONE
                val pillHeight = (orbSize * 0.78f).toInt().coerceAtLeast((40 * density).toInt())
                circleContainer?.layoutParams = LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.WRAP_CONTENT,
                    pillHeight
                )
                circleContainer?.setPadding((14 * density).toInt(), 0, (14 * density).toInt(), 0)
                circleBg?.setColor(Color.parseColor("#EB0B140F"))
                circleBg?.setStroke((1.5 * density).toInt(), Color.parseColor("#CC30D158"))
                circleTimeText?.visibility = View.GONE
                circleChronometer?.visibility = View.VISIBLE
                circleChronometer?.base = base
                circleChronometer?.start()
                circleChronometer?.setTextColor(Color.WHITE)
                circleSubText?.visibility = View.VISIBLE
                circleSubText?.text = activeCategory.uppercase(Locale.ROOT).take(8)
                circleSubText?.setTextColor(Color.parseColor("#99FFFFFF"))

                // Edge line styling - Active (Emerald Green)
                edgeLineBg?.setColor(Color.parseColor("#E60B130E"))
                edgeLineBg?.setStroke((1.5 * density).toInt(), Color.parseColor("#FF30D158"))
                updateDockSide(dockSide)
                edgeLineGrip?.setBackgroundColor(Color.parseColor("#CC30D158"))

                // Card UI - Active Running State
                cardStaticTime?.visibility = View.GONE
                cardChronometer?.visibility = View.VISIBLE
                cardChronometer?.base = base
                cardChronometer?.start()
                cardChronometer?.setTextColor(Color.WHITE)
                cardStatusLabel?.text = "ACTIVE SESSION"
                cardStatusLabel?.setTextColor(Color.parseColor("#FF30D158"))
                cardPauseResumeAction?.text = "⏸ Pause"
            }

            // Actions visibility
            cardPrimaryAction?.visibility = View.GONE
            cardActiveActionRow?.visibility = View.VISIBLE
        } else {
            // Dynamic Island Glass Orb - Idle State (Crisp NoteKar vector icon + subtle status dot)
            dotPulseAnimator?.cancel()
            circleStatusDot?.alpha = 1f
            (circleStatusDot?.background as? GradientDrawable)?.setColor(
                if (mode == "two-way") Color.parseColor("#FF30D158") else Color.parseColor("#FFFF9F0A")
            )
            (circleStatusDot?.layoutParams as? LinearLayout.LayoutParams)?.apply {
                marginStart = (2 * density).toInt()
                marginEnd = 0
            }
            circleStatusDot?.visibility = View.VISIBLE
            circleIconView?.visibility = View.VISIBLE
            circleContainer?.layoutParams = LinearLayout.LayoutParams(orbSize, orbSize)
            circleContainer?.setPadding(0, 0, 0, 0)
            circleBg?.setColor(Color.parseColor("#E6101216"))
            circleBg?.setStroke((1.4 * density).toInt(), Color.parseColor("#38FFFFFF"))
            circleChronometer?.stop()
            circleChronometer?.visibility = View.GONE
            circleTimeText?.visibility = View.GONE
            circleSubText?.visibility = View.GONE

            // Edge line styling - Idle (Subtle Slate / White)
            edgeLineBg?.setColor(Color.parseColor("#E6121418"))
            edgeLineBg?.setStroke((1.2 * density).toInt(), Color.parseColor("#4DFFFFFF"))
            updateDockSide(dockSide)
            edgeLineGrip?.setBackgroundColor(Color.parseColor("#80FFFFFF"))

            // Card UI - Idle State
            cardChronometer?.stop()
            cardChronometer?.visibility = View.GONE
            cardStaticTime?.visibility = View.VISIBLE
            cardStaticTime?.text = "--:--:--"
            cardStaticTime?.setTextColor(Color.parseColor("#66FFFFFF"))
            cardStatusLabel?.text = if (mode == "two-way") "IDLE · READY TO CHECK IN" else "IDLE · READY TO QUICK LOG"
            cardStatusLabel?.setTextColor(Color.parseColor("#80FFFFFF"))

            cardActiveActionRow?.visibility = View.GONE
            cardPrimaryAction?.visibility = View.VISIBLE
            cardPrimaryAction?.text = if (mode == "two-way") "▶ START SESSION (IN)" else "⚡ INSTANT QUICK LOG"
            cardPrimaryAction?.background = GradientDrawable().apply {
                setColor(Color.parseColor("#FF30D158"))
                cornerRadius = 14 * density
            }
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        instance = null
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                stopForeground(STOP_FOREGROUND_REMOVE)
            } else {
                @Suppress("DEPRECATION")
                stopForeground(true)
            }
        } catch (_: Exception) {}
        hideDismissTarget()
        dotPulseAnimator?.cancel()
        undockAnimator?.cancel()
        undockAnimator = null
        tapHandler.removeCallbacksAndMessages(null)
        pendingSingleTap = null
        circleChronometer?.stop()
        cardChronometer?.stop()
        if (floatingView != null) {
            try {
                windowManager?.removeView(floatingView)
            } catch (_: Exception) {}
            floatingView = null
        }
    }

    companion object {
        const val ACTION_STOP = "app.notekar.notekar.STOP_FLOATING_TIMER"
        var instance: FloatingTimerService? = null
        var isAppInForeground: Boolean = false
            private set

        fun setAppInForeground(inForeground: Boolean) {
            isAppInForeground = inForeground
            val current = instance ?: return
            Handler(Looper.getMainLooper()).post {
                current.updateVisibilityForAppState()
            }
        }

        fun start(context: Context) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(context)) {
                return
            }
            try {
                val intent = Intent(context, FloatingTimerService::class.java)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(intent)
                } else {
                    context.startService(intent)
                }
            } catch (_: Exception) {}
        }

        fun stop(context: Context) {
            try {
                val intent = Intent(context, FloatingTimerService::class.java)
                context.stopService(intent)
            } catch (_: Exception) {}
        }

        fun updateState(context: Context) {
            val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val enabled = prefs.getBoolean("flutter.floating_timer_enabled", false)
            if (!enabled) {
                if (instance != null) {
                    stop(context)
                }
                return
            }
            if (instance != null) {
                instance?.updateVisibilityForAppState()
            } else {
                start(context)
            }
        }
    }
}
