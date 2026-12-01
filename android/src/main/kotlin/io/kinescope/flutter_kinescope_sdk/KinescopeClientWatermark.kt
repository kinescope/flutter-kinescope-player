package io.kinescope.flutter_kinescope_sdk

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import android.text.TextPaint
import android.util.TypedValue
import android.view.View
import android.view.ViewGroup
import androidx.annotation.OptIn
import androidx.media3.common.util.UnstableApi
import io.kinescope.sdk.R
import io.kinescope.sdk.player.KinescopeVideoPlayer
import io.kinescope.sdk.view.KinescopePlayerView
import java.util.WeakHashMap
import kotlin.math.ceil
import kotlin.math.hypot
import kotlin.random.Random

/** Watermark from Flutter `PlayerParameters.watermark` (`WatermarkParameters`). */
internal data class KinescopeClientWatermarkStyle(
    val text: String,
    val stripes: Boolean,
) {
    companion object {
        /** `null` when no watermark text was passed. `mode: "stripes"` → rows, anything else → random. */
        fun fromArgs(args: Map<*, *>?): KinescopeClientWatermarkStyle? {
            val map = args?.get("watermark") as? Map<*, *> ?: return null
            val text = (map["text"] as? String)?.trim()?.takeIf { it.isNotEmpty() } ?: return null
            val mode = (map["mode"] as? String)?.trim()
            return KinescopeClientWatermarkStyle(
                text = text,
                stripes = mode.equals("stripes", ignoreCase = true),
            )
        }
    }
}

/**
 * Client-side watermark for the Flutter plugin.
 *
 * kotlin-kinescope-player 0.1.22 draws only the dashboard watermark (`sdk.watermark`) and has
 * no public API for a watermark set from code, so the plugin adds its own layer to the same
 * video content frame. It covers only the picture (letterbox bars stay clean), follows
 * pinch-to-zoom and is installed on every player view: inline, fullscreen and PiP.
 */
@OptIn(UnstableApi::class)
internal object KinescopeClientWatermark {
    private const val VIEW_TAG = "kinescope_flutter_client_watermark"
    private val styles = WeakHashMap<KinescopeVideoPlayer, KinescopeClientWatermarkStyle>()

    fun register(player: KinescopeVideoPlayer, args: Map<*, *>?) {
        val style = KinescopeClientWatermarkStyle.fromArgs(args)
        if (style == null) {
            styles.remove(player)
        } else {
            styles[player] = style
        }
    }

    fun unregister(player: KinescopeVideoPlayer) {
        styles.remove(player)
    }

    /** Adds, updates or removes the watermark layer of [view] for [player]. */
    fun install(view: KinescopePlayerView, player: KinescopeVideoPlayer?) {
        val style = player?.let { styles[it] }
        val host = view.findViewById<ViewGroup>(androidx.media3.ui.R.id.exo_content_frame)
            ?: view.findViewById<ViewGroup>(R.id.kinescope_video_transform_container)
            ?: return
        val existing = host.findViewWithTag<KinescopeClientWatermarkView>(VIEW_TAG)
        if (style == null) {
            existing?.let { host.removeView(it) }
            return
        }
        val watermarkView = existing ?: KinescopeClientWatermarkView(view.context).also {
            it.tag = VIEW_TAG
            host.addView(
                it,
                ViewGroup.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT,
                    ViewGroup.LayoutParams.MATCH_PARENT,
                ),
            )
        }
        watermarkView.style = style
        watermarkView.bringToFront()
    }
}

/**
 * Draws the watermark like the web player and the native SDK: `random` jumps to a random
 * place every few seconds, `stripes` repeats the text in diagonal rows. Never takes touches.
 */
@SuppressLint("ViewConstructor")
internal class KinescopeClientWatermarkView(
    context: Context,
    private val random: Random = Random.Default,
) : View(context) {

    var style: KinescopeClientWatermarkStyle? = null
        set(value) {
            if (field == value) return
            field = value
            visibility = if (value != null) VISIBLE else GONE
            moveRandomly()
            schedule()
            invalidate()
        }

    private var position: Pair<Float, Float> = 0.5f to 0.5f

    private val paint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
        typeface = Typeface.DEFAULT_BOLD
        color = TEXT_COLOR
        setShadowLayer(dp(1.5f), 0f, 0f, SHADOW_COLOR)
    }

    private val tick = Runnable {
        moveRandomly()
        invalidate()
        schedule()
    }

    init {
        isClickable = false
        isFocusable = false
        importantForAccessibility = IMPORTANT_FOR_ACCESSIBILITY_NO
        visibility = GONE
        setWillNotDraw(false)
    }

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        schedule()
    }

    override fun onDetachedFromWindow() {
        removeCallbacks(tick)
        super.onDetachedFromWindow()
    }

    private fun schedule() {
        removeCallbacks(tick)
        val current = style ?: return
        if (current.stripes || !isAttachedToWindow) return
        postDelayed(tick, MOVE_INTERVAL_MS)
    }

    private fun moveRandomly() {
        position = random.nextFloat() to random.nextFloat()
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val current = style ?: return
        if (width <= 0 || height <= 0) return
        updateTextSize(current.text)
        if (current.stripes) {
            drawStripes(canvas, current.text)
        } else {
            drawRandom(canvas, current.text)
        }
    }

    private fun updateTextSize(text: String) {
        paint.textSize = REFERENCE_TEXT_SIZE
        val referenceWidth = paint.measureText(text).coerceAtLeast(1f)
        val target = width * SCALE / referenceWidth * REFERENCE_TEXT_SIZE
        val min = sp(MIN_TEXT_SP)
        val max = (height * MAX_TEXT_HEIGHT_FRACTION).coerceAtLeast(min)
        paint.textSize = target.coerceIn(min, max)
    }

    private fun drawRandom(canvas: Canvas, text: String) {
        val textWidth = paint.measureText(text)
        val metrics = paint.fontMetrics
        val textHeight = metrics.descent - metrics.ascent
        val margin = dp(EDGE_MARGIN_DP)
        val freeX = (width - textWidth - 2 * margin).coerceAtLeast(0f)
        val freeY = (height - textHeight - 2 * margin).coerceAtLeast(0f)
        val (fx, fy) = position
        canvas.drawText(text, margin + freeX * fx, margin + freeY * fy - metrics.ascent, paint)
    }

    private fun drawStripes(canvas: Canvas, text: String) {
        val textWidth = paint.measureText(text)
        val metrics = paint.fontMetrics
        val textHeight = metrics.descent - metrics.ascent
        if (textWidth <= 0f || textHeight <= 0f) return
        val stepX = textWidth + textHeight * 2f
        val stepY = textHeight * STRIPE_ROW_SPACING
        val cx = width / 2f
        val cy = height / 2f
        val radius = hypot(width.toFloat(), height.toFloat()) / 2f
        val rows = ceil(radius / stepY).toInt().coerceAtMost(MAX_STRIPE_STEPS)
        val cols = (ceil(radius / stepX).toInt() + 1).coerceAtMost(MAX_STRIPE_STEPS)
        canvas.save()
        canvas.rotate(STRIPE_ANGLE, cx, cy)
        for (row in -rows..rows) {
            val shift = if (row % 2 == 0) 0f else stepX / 2f
            val y = cy + row * stepY
            for (col in -cols..cols) {
                canvas.drawText(text, cx + col * stepX + shift - textWidth / 2f, y, paint)
            }
        }
        canvas.restore()
    }

    private fun dp(value: Float): Float =
        TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, value, resources.displayMetrics)

    private fun sp(value: Float): Float =
        TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, value, resources.displayMetrics)

    private companion object {
        const val MOVE_INTERVAL_MS = 6_000L
        val TEXT_COLOR: Int = Color.argb(102, 255, 255, 255) // white, 40 %
        const val SHADOW_COLOR = 0x59000000
        const val SCALE = 0.25f
        const val REFERENCE_TEXT_SIZE = 100f
        const val MIN_TEXT_SP = 10f
        const val MAX_TEXT_HEIGHT_FRACTION = 0.15f
        const val EDGE_MARGIN_DP = 8f
        const val STRIPE_ANGLE = -30f
        const val STRIPE_ROW_SPACING = 4f
        const val MAX_STRIPE_STEPS = 50
    }
}
