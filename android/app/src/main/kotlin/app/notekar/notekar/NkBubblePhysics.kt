package app.notekar.notekar

import android.animation.ValueAnimator
import android.view.View
import android.view.animation.OvershootInterpolator

/**
 * Edge-snapping physics helpers for floating bubble views.
 */
object NkBubblePhysics {

    private const val SNAP_DURATION_MS = 260L
    private const val OVERSHOOT_TENSION = 1.1f

    /**
     * Computes the target X coordinate to snap the bubble to the nearest horizontal screen edge.
     */
    fun computeEdgeSnapX(
        currentX: Float,
        screenWidth: Int,
        bubbleWidth: Int,
        edgeMarginPx: Int
    ): Float {
        val bubbleCenterX = currentX + bubbleWidth / 2f
        val leftX = edgeMarginPx.toFloat()
        val rightX = (screenWidth - bubbleWidth - edgeMarginPx).coerceAtLeast(edgeMarginPx).toFloat()
        return if (bubbleCenterX < screenWidth / 2f) leftX else rightX
    }

    /**
     * Animates a view horizontally toward [targetX] with an overshoot spring feel,
     * invoking [onUpdate] on each animation frame with the interpolated X value.
     */
    fun animateSnapToEdge(
        view: View,
        targetX: Float,
        onUpdate: (Float) -> Unit
    ): ValueAnimator {
        return animateSnapToEdge(view.x, targetX, onUpdate)
    }

    /**
     * Animates horizontally from [startX] toward [targetX] with an overshoot spring feel,
     * invoking [onUpdate] on each animation frame with the interpolated X value.
     */
    fun animateSnapToEdge(
        startX: Float,
        targetX: Float,
        onUpdate: (Float) -> Unit
    ): ValueAnimator {
        return ValueAnimator.ofFloat(startX, targetX).apply {
            duration = SNAP_DURATION_MS
            interpolator = OvershootInterpolator(OVERSHOOT_TENSION)
            addUpdateListener { animator ->
                onUpdate(animator.animatedValue as Float)
            }
            start()
        }
    }
}
