package io.kinescope.flutter_kinescope_sdk

import android.view.View
import android.view.ViewTreeObserver
import androidx.annotation.OptIn
import androidx.media3.common.Player
import androidx.media3.common.util.UnstableApi
import androidx.media3.exoplayer.ExoPlayer
import io.kinescope.sdk.R
import io.kinescope.sdk.models.videos.KinescopeVideo
import io.kinescope.sdk.player.KinescopePlayerOptions
import io.kinescope.sdk.player.KinescopeVideoPlayer
import io.kinescope.sdk.utils.LiveInformerFormatter
import io.kinescope.sdk.view.KinescopePlayerView
import java.util.WeakHashMap

/**
 * Per-element chrome flags from Flutter (`showPlayPauseButton`, `showSeekBar`, …).
 * `null` keeps the value derived from `controls`.
 */
internal data class KinescopeChromeOverrides(
    val playPause: Boolean? = null,
    val seekBar: Boolean? = null,
    val time: Boolean? = null,
    val options: Boolean? = null,
    val chapters: Boolean? = null,
    val subtitles: Boolean? = null,
    val fullscreenButton: Boolean? = null,
) {
    val isEmpty: Boolean
        get() = this == KinescopeChromeOverrides()

    fun applyTo(target: KinescopePlayerOptions) {
        playPause?.let { target.showPlayPauseButton = it }
        seekBar?.let { target.showSeekBar = it }
        time?.let { target.showDuration = it }
        options?.let { target.showOptionsButton = it }
        chapters?.let { target.showChaptersButton = it }
        subtitles?.let { target.showSubtitlesButton = it }
        fullscreenButton?.let {
            // The native view reads `fullscreen` for the button; programmatic
            // enter/exit fullscreen keeps working when it is hidden.
            target.fullscreen = it
            target.showFullscreenButton = it
        }
    }

    fun matches(target: KinescopePlayerOptions): Boolean =
        (playPause == null || target.showPlayPauseButton == playPause) &&
            (seekBar == null || target.showSeekBar == seekBar) &&
            (time == null || target.showDuration == time) &&
            (options == null || target.showOptionsButton == options) &&
            (chapters == null || target.showChaptersButton == chapters) &&
            (subtitles == null || target.showSubtitlesButton == subtitles) &&
            (fullscreenButton == null || target.fullscreen == fullscreenButton)

    companion object {
        fun fromArgs(args: Map<*, *>?): KinescopeChromeOverrides? {
            fun flag(key: String) = args?.get(key) as? Boolean
            return KinescopeChromeOverrides(
                playPause = flag("showPlayPauseButton"),
                seekBar = flag("showSeekBar"),
                time = flag("showTime"),
                options = flag("showOptionsButton"),
                chapters = flag("showChaptersButton"),
                subtitles = flag("showSubtitlesButton"),
                fullscreenButton = flag("showFullscreenButton"),
            ).takeUnless { it.isEmpty }
        }
    }
}

/**
 * Keeps the native chrome right inside Flutter:
 *
 * - **Relayout after resize.** The SDK lays out the control bar in `onSizeChanged`, inside the
 *   layout pass. When Flutter resizes the PlatformView (rotation, leaving fullscreen) those
 *   changes can be dropped, leaving the bar laid out for the old width. The chrome is laid out
 *   again right after the pass.
 * - **Per-element flags.** `refreshPlayerChrome()` / `applyTemplateOptions()` call
 *   `syncLegacyChromeFlags()`, which resets the `show*` flags from `controls`. Before each draw
 *   the flags are put back and the chrome is laid out again, without that sync.
 * - **Screen stays on** while the video is playing (`View.keepScreenOn`).
 * - **No poster flash on live.** For a broadcast that is on air and starts by itself, the SDK
 *   shows the default stand-in, then the video poster with the live badge, then the first
 *   frame. The poster is kept hidden until the first frame (black, like the web player).
 *
 * `KinescopePlayerView.setIsFullscreen` re-runs the chrome layout and visibility without the
 * legacy sync, so it is used with the view's own fullscreen state.
 */
@OptIn(UnstableApi::class)
internal object KinescopeChromeSupport {
    private val overrides = WeakHashMap<KinescopeVideoPlayer, KinescopeChromeOverrides>()

    /** Players created with `showPoster: false`. */
    private val posterDisabled = WeakHashMap<KinescopeVideoPlayer, Boolean>()
    private val installed = WeakHashMap<KinescopePlayerView, Installation>()

    fun register(player: KinescopeVideoPlayer, args: Map<*, *>?) {
        if (args?.get("showPoster") == false) {
            posterDisabled[player] = true
        } else {
            posterDisabled.remove(player)
        }
        val value = KinescopeChromeOverrides.fromArgs(args)
        if (value == null) {
            overrides.remove(player)
        } else {
            overrides[player] = value
        }
    }

    fun unregister(player: KinescopeVideoPlayer) {
        posterDisabled.remove(player)
        overrides.remove(player)
    }

    /**
     * Live on air that starts by itself: hides the SDK poster (default stand-in, then the
     * poster with the live badge) until the first frame. Call right after anything that may
     * re-apply the poster (`refreshPlayerChrome`, `applyTemplateOptions`).
     *
     * @return `true` when the poster was hidden.
     */
    fun hideLivePosterBeforeFirstFrame(
        view: KinescopePlayerView,
        player: KinescopeVideoPlayer,
    ): Boolean {
        val poster = view.findViewById<View>(R.id.poster_iv) ?: return false
        if (poster.visibility != View.VISIBLE) {
            return false
        }
        val video = player.getVideo() ?: return false
        val exoPlayer = player.exoPlayer ?: return false
        if (!video.isLive || !exoPlayer.playWhenReady || isScheduledLiveNotStarted(video)) {
            return false
        }
        poster.visibility = View.GONE
        return true
    }

    /**
     * `showPoster: false`: the SDK has no option for it and shows the video poster (or the
     * default stand-in) before the first frame of every video. Kept hidden — black instead.
     *
     * @return `true` when the poster was hidden.
     */
    fun hidePosterIfDisabled(view: KinescopePlayerView, player: KinescopeVideoPlayer): Boolean {
        if (posterDisabled[player] != true) {
            return false
        }
        val poster = view.findViewById<View>(R.id.poster_iv) ?: return false
        if (poster.visibility != View.VISIBLE) {
            return false
        }
        poster.visibility = View.GONE
        return true
    }

    /** A live video whose scheduled start (`live.starts_at`) is still ahead. */
    fun isScheduledLiveNotStarted(video: KinescopeVideo): Boolean {
        if (!video.isLive) {
            return false
        }
        val startsAt = video.live?.startsAt?.takeIf { it.isNotBlank() } ?: return false
        val startMs = LiveInformerFormatter.parseLiveStartDateMillis(startsAt) ?: return false
        return startMs > System.currentTimeMillis()
    }

    /** [fullscreen]: the view's own state — `false` inline, `true` for the fullscreen overlay. */
    fun install(view: KinescopePlayerView, player: KinescopeVideoPlayer, fullscreen: Boolean) {
        installed[view]?.uninstall()
        installed[view] = Installation(view, player, fullscreen).also { it.install() }
    }

    private class Installation(
        private val view: KinescopePlayerView,
        private val player: KinescopeVideoPlayer,
        private val fullscreen: Boolean,
    ) {
        private var observedPlayer: ExoPlayer? = null
        private var relayoutPending = false

        private val relayout = Runnable {
            relayoutPending = false
            view.setIsFullscreen(fullscreen)
        }

        private val playbackListener = object : Player.Listener {
            override fun onIsPlayingChanged(isPlaying: Boolean) {
                view.keepScreenOn = isPlaying
            }
        }

        private val preDraw = ViewTreeObserver.OnPreDrawListener {
            observePlayer()
            var redraw = KinescopeChromeSupport.hideLivePosterBeforeFirstFrame(view, player)
            if (KinescopeChromeSupport.hidePosterIfDisabled(view, player)) {
                redraw = true
            }
            val wanted = overrides[player]
            val options = player.kinescopePlayerOptions
            if (wanted != null && !wanted.matches(options)) {
                wanted.applyTo(options)
                view.setIsFullscreen(fullscreen)
                redraw = true
            }
            !redraw // false skips this frame and draws again with the right state
        }


        private val layoutChange = View.OnLayoutChangeListener { _, l, t, r, b, oldL, oldT, oldR, oldB ->
            if ((r - l != oldR - oldL || b - t != oldB - oldT) && r > l && b > t && !relayoutPending) {
                relayoutPending = true
                view.post(relayout)
            }
        }

        private val attachState = object : View.OnAttachStateChangeListener {
            override fun onViewAttachedToWindow(v: View) {
                v.viewTreeObserver.addOnPreDrawListener(preDraw)
                observePlayer()
            }

            override fun onViewDetachedFromWindow(v: View) {
                v.viewTreeObserver.removeOnPreDrawListener(preDraw)
                stopObserving()
            }
        }

        fun install() {
            view.addOnLayoutChangeListener(layoutChange)
            view.addOnAttachStateChangeListener(attachState)
            if (view.isAttachedToWindow) {
                attachState.onViewAttachedToWindow(view)
            }
        }

        fun uninstall() {
            view.removeOnLayoutChangeListener(layoutChange)
            view.removeOnAttachStateChangeListener(attachState)
            view.viewTreeObserver.removeOnPreDrawListener(preDraw)
            view.removeCallbacks(relayout)
            stopObserving()
        }

        /** ExoPlayer can appear after the view, or be swapped (offline DRM engine). */
        private fun observePlayer() {
            val current = player.exoPlayer
            if (current === observedPlayer) {
                return
            }
            observedPlayer?.removeListener(playbackListener)
            observedPlayer = current
            current?.addListener(playbackListener)
            view.keepScreenOn = current?.isPlaying == true
        }

        private fun stopObserving() {
            observedPlayer?.removeListener(playbackListener)
            observedPlayer = null
            view.keepScreenOn = false
        }
    }
}
