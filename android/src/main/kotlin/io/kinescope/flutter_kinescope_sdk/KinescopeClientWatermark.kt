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
import androidx.annotation.ColorInt
import androidx.annotation.OptIn
import androidx.media3.common.util.UnstableApi
import io.kinescope.sdk.R
import io.kinescope.sdk.models.videos.KinescopeSdkWatermark
import io.kinescope.sdk.player.KinescopeVideoPlayer
import io.kinescope.sdk.view.KinescopePlayerView
import java.util.WeakHashMap
import kotlin.math.ceil
import kotlin.math.hypot
import kotlin.random.Random

/**
 * Watermark from Flutter `PlayerParameters.watermark` (`WatermarkParameters`), resolved the same
 * way as the server watermark in kotlin-kinescope-player (`KinescopeWatermarkStyle`): defaults
 * applied, CSS values converted for Android.
 */
internal data class KinescopeClientWatermarkStyle(
    val text: String,
    val mode: Mode = Mode.RANDOM,
    val scale: Float = DEFAULT_SCALE,
    val visibleMs: Long = 0L,
    val hiddenMs: Long = 0L,
    @ColorInt val color: Int = DEFAULT_COLOR,
) {
    enum class Mode { RANDOM, STRIPES }

    /** Shown for [visibleMs], hidden for [hiddenMs], in turn. */
    val blinks: Boolean
        get() = visibleMs > 0L && hiddenMs > 0L

    companion object {
        const val DEFAULT_SCALE = 0.25f
        val DEFAULT_COLOR: Int = Color.argb(102, 255, 255, 255) // white, 40 %

        /**
         * `args["watermark"]` from Flutter: `text`, `mode`, `scale`, `displayTimeout`
         * (a number or `{visible, hidden}`), `color`. `null` when the text is blank.
         */
        fun fromArgs(args: Map<*, *>?): KinescopeClientWatermarkStyle? {
            val map = args?.get("watermark") as? Map<*, *> ?: return null
            return from(
                KinescopeSdkWatermark(
                    text = map["text"] as? String,
                    mode = map["mode"] as? String,
                    scale = (map["scale"] as? Number)?.toFloat(),
                    displayTimeout = map["displayTimeout"],
                    color = map["color"] as? String,
                ),
            )
        }

        /** Same rules as the native `KinescopeWatermarkStyle.from`. */
        fun from(source: KinescopeSdkWatermark?): KinescopeClientWatermarkStyle? {
            val text = source?.text?.trim()?.takeIf { it.isNotEmpty() } ?: return null
            val (visible, hidden) = parseTimeout(source.displayTimeout)
            return KinescopeClientWatermarkStyle(
                text = text,
                mode = if (source.mode.equals("stripes", ignoreCase = true)) Mode.STRIPES else Mode.RANDOM,
                scale = source.scale?.takeIf { it.isFinite() && it > 0f }?.coerceAtMost(1f) ?: DEFAULT_SCALE,
                visibleMs = visible,
                hiddenMs = hidden,
                color = parseCssColor(source.color) ?: DEFAULT_COLOR,
            )
        }

        /** Number → same visible and hidden time; `{visible, hidden}` → as given. */
        internal fun parseTimeout(value: Any?): Pair<Long, Long> = when (value) {
            is Number -> value.toLong().coerceAtLeast(0L).let { it to it }
            is Map<*, *> -> {
                val visible = (value["visible"] as? Number)?.toLong()?.coerceAtLeast(0L) ?: 0L
                val hidden = (value["hidden"] as? Number)?.toLong()?.coerceAtLeast(0L) ?: visible
                visible to hidden
            }
            else -> 0L to 0L
        }

        /** CSS `#RGB`, `#RGBA`, `#RRGGBB`, `#RRGGBBAA` → ARGB int; `null` if invalid. */
        @ColorInt
        internal fun parseCssColor(value: String?): Int? {
            val hex = value?.trim()?.removePrefix("#") ?: return null
            if (hex.any { Character.digit(it, 16) < 0 }) return null
            val full = when (hex.length) {
                3, 4 -> hex.map { "$it$it" }.joinToString("")
                6, 8 -> hex
                else -> return null
            }
            val r = full.substring(0, 2).toInt(16)
            val g = full.substring(2, 4).toInt(16)
            val b = full.substring(4, 6).toInt(16)
            val a = if (full.length == 8) full.substring(6, 8).toInt(16) else 255
            return Color.argb(a, r, g, b)
        }
    }
}

/**
 * Client-side watermark for the Flutter plugin.
 *
 * kotlin-kinescope-player draws only the dashboard watermark (`sdk.watermark`) and has no
 * public API for a watermark set from code, so the plugin adds its own layer to the same
 * video content frame, drawn exactly like the native one. It covers only the picture
 * (letterbox bars stay clean), follows pinch-to-zoom and is installed on every player view:
 * inline, fullscreen, PiP and offline.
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
        watermarkView.watermark = style
        watermarkView.bringToFront()
    }
}

/**
 * Port of the native `KinescopeWatermarkView`: `random` jumps to a random place, `stripes`
 * repeats in diagonal rows, `displayTimeout` makes it blink. Never takes touches.
 */
@SuppressLint("ViewConstructor")
internal class KinescopeClientWatermarkView(
    context: Context,
    private val random: Random = Random.Default,
) : View(context) {

    var watermark: KinescopeClientWatermarkStyle? = null
        set(value) {
            if (field == value) return
            field = value
            textShown = true
            visibility = if (value != null) VISIBLE else GONE
            moveRandomly()
            schedule()
            invalidate()
        }

    /** Top-left of the random-mode text as a fraction of the free space. */
    private var position: Pair<Float, Float> = 0.5f to 0.5f

    private var textShown = true

    private val paint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
        typeface = Typeface.DEFAULT_BOLD
        setShadowLayer(dp(1.5f), 0f, 0f, SHADOW_COLOR)
    }

    private val tick = Runnable { onTick() }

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
        val wm = watermark ?: return
        if (!isAttachedToWindow) return
        val delay = when {
            wm.blinks -> if (textShown) wm.visibleMs else wm.hiddenMs
            wm.mode == KinescopeClientWatermarkStyle.Mode.RANDOM -> MOVE_INTERVAL_MS
            else -> return
        }
        postDelayed(tick, delay)
    }

    private fun onTick() {
        val wm = watermark ?: return
        if (wm.blinks) {
            textShown = !textShown
            if (textShown) moveRandomly()
        } else {
            moveRandomly()
        }
        invalidate()
        schedule()
    }

    private fun moveRandomly() {
        position = random.nextFloat() to random.nextFloat()
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val wm = watermark ?: return
        if (!textShown || width <= 0 || height <= 0) return
        paint.color = wm.color
        updateTextSize(wm)
        when (wm.mode) {
            KinescopeClientWatermarkStyle.Mode.RANDOM -> drawRandom(canvas, wm.text)
            KinescopeClientWatermarkStyle.Mode.STRIPES -> drawStripes(canvas, wm.text)
        }
    }

    private fun updateTextSize(wm: KinescopeClientWatermarkStyle) {
        paint.textSize = REFERENCE_TEXT_SIZE
        val referenceWidth = paint.measureText(wm.text).coerceAtLeast(1f)
        val target = width * wm.scale / referenceWidth * REFERENCE_TEXT_SIZE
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
        // Bounded: a degenerate font (zero metrics) must not turn into millions of draw calls.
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
        /** Random mode without blinking: how often the text jumps. */
        const val MOVE_INTERVAL_MS = 6_000L
        const val SHADOW_COLOR = 0x59000000
        const val REFERENCE_TEXT_SIZE = 100f
        const val MIN_TEXT_SP = 10f
        const val MAX_TEXT_HEIGHT_FRACTION = 0.15f
        const val EDGE_MARGIN_DP = 8f
        const val STRIPE_ANGLE = -30f
        const val STRIPE_ROW_SPACING = 4f
        const val MAX_STRIPE_STEPS = 50
    }
}
