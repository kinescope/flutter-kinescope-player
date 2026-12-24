package io.kinescope.flutter_kinescope_sdk

import android.content.Context
import android.os.Handler
import android.os.Looper
import androidx.annotation.OptIn
import androidx.media3.common.C
import androidx.media3.common.Player
import androidx.media3.common.util.UnstableApi
import io.flutter.plugin.common.EventChannel
import io.kinescope.sdk.models.videos.KinescopeVideo
import io.kinescope.sdk.player.KinescopePlayerOptions
import io.kinescope.sdk.player.KinescopeVideoPlayer
import io.kinescope.sdk.view.KinescopePlayerView
import java.util.concurrent.atomic.AtomicLong

@OptIn(UnstableApi::class)
class KinescopePlayerRegistry(
    private val eventSink: (Map<String, Any?>) -> Unit,
) {
    private val players = mutableMapOf<Long, PlayerEntry>()
    private val nextId = AtomicLong(1)
    private val mainHandler = Handler(Looper.getMainLooper())
    private val chromeRefreshListeners = mutableMapOf<Long, () -> Unit>()
    private val viewHideHandlers = mutableMapOf<Long, () -> Unit>()
    private val fullscreenExitHandlers = mutableMapOf<Long, () -> Unit>()
    private val fullscreenEnterHandlers = mutableMapOf<Long, () -> Unit>()

    data class PlayerEntry(
        val player: KinescopeVideoPlayer,
        var playerView: KinescopePlayerView? = null,
        val listener: Player.Listener,
        val timeUpdateRunnable: Runnable,
        val texttrackPreference: Boolean?,
        /** `null`: native default (0.1.24) — rotate to fullscreen while the button is shown. */
        val fullscreenOnRotate: Boolean? = null,
        /** `preload: false` (and no autoplay): load only metadata until the first play. */
        val deferMediaUntilPlay: Boolean = false,
        /**
         * `autoplay` from Flutter. The native option is kept off and playback is started by
         * the plugin once a view is attached: a view attached to a player that is already
         * playing never gets `onIsPlayingChanged(true)`, so it stays black with a Play button.
         */
        val autoplayRequested: Boolean = false,
    ) {
        /** The attached inline view renders into a SurfaceView (see [requiresSecureSurface]). */
        var viewSecureSurface = false
        var mediaDeferred = false
        var restoreVideoTrack = false
        var restoreAudioTrack = false

        /**
         * Set by [loadVideo]: `ready` is still owed to Flutter for this load. ExoPlayer can
         * reach READY already playing (autoplay), and then only `playing` was sent, so apps
         * that wait for `ready` after `load` kept their loading overlay over a playing video.
         */
        var readyPending = false
    }

    fun create(context: Context, args: Map<*, *>?): Long {
        val options = KinescopePlayerOptionsFactory.fromMap(args)
        val texttrackPreference = args?.get("texttrack") as? Boolean

        val id = nextId.getAndIncrement()
        val autoplayRequested = options.autoplay
        options.autoplay = false
        val player = KinescopeVideoPlayer(context, options)
        KinescopeClientWatermark.register(player, args)
        KinescopeChromeSupport.register(player, args)
        if (KinescopePlayerOptionsFactory.subtitlesOnLoad(args)) {
            player.setShowSubtitles(true)
        }
        val referer = options.referer?.trim()
        if (!referer.isNullOrEmpty()) {
            player.setReferer(referer)
        }
        var entryRef: PlayerEntry? = null

        val timeUpdateRunnable = object : Runnable {
            override fun run() {
                val entry = entryRef ?: return
                val exoPlayer = entry.player.exoPlayer ?: return
                val durationMs = exoPlayer.duration
                if (durationMs <= 0) {
                    mainHandler.postDelayed(this, TIME_UPDATE_INTERVAL_MS)
                    return
                }
                val currentMs = exoPlayer.currentPosition
                val percent = ((currentMs.toDouble() / durationMs.toDouble()) * 100).toInt()
                emit(
                    id,
                    mapOf(
                        "type" to "timeUpdate",
                        "currentTime" to currentMs / 1000.0,
                        "percent" to percent,
                    ),
                )
                mainHandler.postDelayed(this, TIME_UPDATE_INTERVAL_MS)
            }
        }

        val listener = object : Player.Listener {
            override fun onPlayWhenReadyChanged(playWhenReady: Boolean, reason: Int) {
                if (playWhenReady) {
                    entryRef?.let { releaseDeferredMedia(it) }
                }
            }

            override fun onPlaybackStateChanged(playbackState: Int) {
                when (playbackState) {
                    Player.STATE_IDLE -> emit(id, statusEvent("unknown"))
                    Player.STATE_BUFFERING -> emit(id, statusEvent("waiting"))
                    Player.STATE_READY -> {
                        val readySent = entryRef?.let { emitReadyIfPending(id, it) } ?: false
                        if (player.exoPlayer?.isPlaying == true) {
                            emit(id, statusEvent("playing"))
                        } else if (!readySent) {
                            emit(id, statusEvent("ready"))
                        }
                    }
                    Player.STATE_ENDED -> emit(id, statusEvent("ended"))
                }
            }

            override fun onIsPlayingChanged(isPlaying: Boolean) {
                if (isPlaying) {
                    // `ready` always comes before the first `playing` of a load.
                    entryRef?.let { emitReadyIfPending(id, it) }
                    emit(id, statusEvent("playing"))
                    mainHandler.removeCallbacks(timeUpdateRunnable)
                    mainHandler.post(timeUpdateRunnable)
                } else {
                    val state = player.exoPlayer?.playbackState
                    if (state == Player.STATE_ENDED) {
                        emit(id, statusEvent("ended"))
                    } else if (state == Player.STATE_READY) {
                        emit(id, statusEvent("pause"))
                    }
                    mainHandler.removeCallbacks(timeUpdateRunnable)
                }
            }
        }

        val entry = PlayerEntry(
            player = player,
            listener = listener,
            timeUpdateRunnable = timeUpdateRunnable,
            texttrackPreference = texttrackPreference,
            fullscreenOnRotate = args?.get("fullscreenOnRotate") as? Boolean,
            deferMediaUntilPlay = args?.get("preload") == false && !autoplayRequested,
            autoplayRequested = autoplayRequested,
        )
        entryRef = entry
        players[id] = entry
        scheduleListenerAttach(id, player, listener)
        emit(id, statusEvent("init"))
        return id
    }

    /**
     * [KinescopeVideoPlayer] may expose [KinescopeVideoPlayer.exoPlayer] = null right after
     * construction. Retry until the engine exists so status / timeUpdate streams work.
     */
    private fun scheduleListenerAttach(
        playerId: Long,
        player: KinescopeVideoPlayer,
        listener: Player.Listener,
        attempt: Int = 0,
    ) {
        val exoPlayer = player.exoPlayer
        if (exoPlayer != null) {
            exoPlayer.addListener(listener)
            return
        }
        if (attempt >= LISTENER_ATTACH_MAX_ATTEMPTS) {
            return
        }
        mainHandler.postDelayed(
            {
                if (players[playerId]?.player !== player) {
                    return@postDelayed
                }
                scheduleListenerAttach(playerId, player, listener, attempt + 1)
            },
            LISTENER_ATTACH_RETRY_MS,
        )
    }

    fun setChromeRefreshListener(playerId: Long, listener: (() -> Unit)?) {
        if (listener == null) {
            chromeRefreshListeners.remove(playerId)
        } else {
            chromeRefreshListeners[playerId] = listener
        }
    }

    fun attachView(playerId: Long, playerView: KinescopePlayerView) {
        val entry = getEntry(playerId)
        // The view this one replaces when Flutter recreates the PlatformView: the new view is
        // created before the old one is disposed, so the old view still holds the player.
        // (After setPlayer(null) a view has already reset its state.)
        val previousView = entry.playerView?.takeIf { it !== playerView }
        entry.playerView = playerView
        playerView.visibility = android.view.View.VISIBLE
        KinescopeClientWatermark.install(playerView, entry.player)
        if (KinescopePipRegistry.isPictureInPictureSessionActive) {
            // PiP overlay owns the shared surface — only remember the inline view.
            return
        }
        if (previousView != null && entry.player.getVideo() != null) {
            // SDK hand-over: moves "playback started", live state, poster and the play/pause
            // icon to the new view. A plain setPlayer() loses them (black view + Play button).
            KinescopePlayerView.switchTargetView(previousView, playerView, entry.player)
        } else {
            playerView.setPlayer(entry.player)
        }
        playerView.applyTemplateOptions()
        if (entry.player.getVideo() != null) {
            KinescopeVideoSurfaceHelper.restoreVideoSurface(playerView)
            KinescopeVideoSurfaceHelper.attachPlayer(playerView, entry.player)
            playerView.refreshPlayerChrome()
            startRequestedAutoplay(entry)
            KinescopeChromeSupport.hideLivePosterBeforeFirstFrame(playerView, entry.player)
            notifyChromeRefreshed(playerId)
        }
    }

    /** Starts `autoplay` once the video is loaded and a view is attached to see it start. */
    private fun startRequestedAutoplay(entry: PlayerEntry) {
        if (!entry.autoplayRequested || entry.playerView == null) {
            return
        }
        if (entry.player.getVideo() == null || entry.player.exoPlayer?.playWhenReady == true) {
            return
        }
        entry.player.play()
    }

    fun clearViewReference(playerId: Long) {
        val entry = players[playerId] ?: return
        entry.playerView = null
    }

    fun setViewHideHandler(playerId: Long, handler: (() -> Unit)?) {
        if (handler == null) {
            viewHideHandlers.remove(playerId)
        } else {
            viewHideHandlers[playerId] = handler
        }
    }

    fun setFullscreenExitHandler(playerId: Long, handler: (() -> Unit)?) {
        if (handler == null) {
            fullscreenExitHandlers.remove(playerId)
        } else {
            fullscreenExitHandlers[playerId] = handler
        }
    }

    fun exitFullscreen(playerId: Long) {
        fullscreenExitHandlers[playerId]?.invoke()
    }

    fun setFullscreenEnterHandler(playerId: Long, handler: (() -> Unit)?) {
        if (handler == null) {
            fullscreenEnterHandlers.remove(playerId)
        } else {
            fullscreenEnterHandlers[playerId] = handler
        }
    }

    fun enterFullscreen(playerId: Long) {
        fullscreenEnterHandlers[playerId]?.invoke()
    }

    fun detachView(playerId: Long) {
        val entry = players[playerId] ?: return
        entry.playerView?.let { view ->
            // Keep ExoPlayer alive — PlatformViews are often recreated while PiP/fullscreen
            // overlays still own playback (especially on low-memory devices).
            KinescopeVideoSurfaceHelper.unbindView(view, entry.player)
            entry.playerView = null
        }
    }

    fun hideView(playerId: Long) {
        viewHideHandlers[playerId]?.invoke()
        val entry = players[playerId] ?: return
        entry.playerView?.let { view ->
            KinescopeVideoSurfaceHelper.teardown(view, entry.player)
        }
    }

    fun get(playerId: Long): KinescopeVideoPlayer = getEntry(playerId).player

    /**
     * Protected HLS (Widevine, live) plays through the secure decoder since native 0.1.23,
     * which renders only into a SurfaceView.
     */
    fun requiresSecureSurface(playerId: Long): Boolean =
        players[playerId]?.player?.getVideo()?.requiresHlsWidevine == true

    fun markViewSurface(playerId: Long, secureSurface: Boolean) {
        players[playerId]?.viewSecureSurface = secureSurface
    }

    /** `false` once a newer PlatformView has attached (view recreated for a SurfaceView). */
    fun isCurrentView(playerId: Long, playerView: KinescopePlayerView): Boolean =
        players[playerId]?.playerView === playerView

    fun fullscreenOnRotate(playerId: Long): Boolean? =
        players[playerId]?.fullscreenOnRotate

    /**
     * [startPositionMs]: where playback starts, passed to the native `loadVideo` so the player
     * opens the media there instead of loading the start and seeking (faster, also for DRM).
     * `null` keeps `PlayerParameters.t`. Ignored for live.
     */
    fun loadVideo(
        playerId: Long,
        videoId: String,
        startPositionMs: Long?,
        onSuccess: () -> Unit,
        onFailed: (Throwable?) -> Unit,
    ) {
        val entry = getEntry(playerId)
        val player = entry.player
        entry.readyPending = true
        when (entry.texttrackPreference) {
            true -> player.setShowSubtitles(true)
            false -> player.setShowSubtitles(false)
            null -> Unit
        }
        if (entry.deferMediaUntilPlay) {
            deferMedia(entry)
        }
        player.loadVideo(
            videoId,
            startPositionMs = startPositionMs?.coerceAtLeast(0L),
            onSuccess = { video ->
                mainHandler.post {
                    applyQualityMapLabels(entry, video)
                    entry.playerView?.applyTemplateOptions()
                    entry.playerView?.refreshPlayerChrome()
                    // Later loads (controller.load) with a view already attached.
                    startRequestedAutoplay(entry)
                    entry.playerView?.let {
                        KinescopeChromeSupport.hideLivePosterBeforeFirstFrame(it, player)
                    }
                    if (video?.requiresHlsWidevine == true &&
                        entry.playerView != null &&
                        !entry.viewSecureSurface
                    ) {
                        // Secure decoder output is black in the TextureView: ask Flutter to
                        // recreate the PlatformView; the factory then picks a SurfaceView.
                        emit(playerId, mapOf("type" to "recreateView"))
                    }
                    if (video != null &&
                        player.kinescopePlayerOptions.showLiveAwaitingCover &&
                        KinescopeChromeSupport.isScheduledLiveNotStarted(video)
                    ) {
                        // Opt-in (`PlayerParameters.showLiveAwaitingCover`), only before a
                        // scheduled broadcast.
                        entry.playerView?.showLiveAwaitingCover()
                    }
                    notifyChromeRefreshed(playerId)
                    onSuccess()
                }
            },
            onFailed = { error ->
                mainHandler.post {
                    entry.readyPending = false
                    onFailed(error)
                }
            },
        )
    }

    /** Sends `ready` once per [loadVideo]. Returns `true` when it was sent now. */
    private fun emitReadyIfPending(playerId: Long, entry: PlayerEntry): Boolean {
        if (!entry.readyPending) {
            return false
        }
        entry.readyPending = false
        emit(playerId, statusEvent("ready"))
        return true
    }

    private fun applyQualityMapLabels(entry: PlayerEntry, video: KinescopeVideo?) {
        val qualityMap = video?.qualityMap ?: return
        val names = linkedMapOf<Int, String>()
        for (item in qualityMap) {
            val name = item.name.trim()
            if (name.isEmpty()) {
                continue
            }
            if (item.height > 0) {
                names[item.height] = name
            }
            Regex("""(\d+)""").find(name)?.groupValues?.getOrNull(1)?.toIntOrNull()?.let { digits ->
                names[digits] = name
            }
        }
        if (names.isEmpty()) {
            return
        }
        entry.player.setQualityNamesByHeight(names)
        entry.playerView?.setQualityNamesByHeight(names)
    }

    /**
     * `preload: false`: disable video + audio tracks before `loadVideo`, so ExoPlayer reads only
     * the manifest (duration, poster, chrome reach READY with the play button) and no segments.
     * Tracks come back on the first play — native button, `play()` from Flutter or autopause.
     */
    private fun deferMedia(entry: PlayerEntry) {
        if (entry.mediaDeferred) {
            return
        }
        val exoPlayer = entry.player.exoPlayer ?: return
        val params = exoPlayer.trackSelectionParameters
        entry.restoreVideoTrack = !params.disabledTrackTypes.contains(C.TRACK_TYPE_VIDEO)
        entry.restoreAudioTrack = !params.disabledTrackTypes.contains(C.TRACK_TYPE_AUDIO)
        exoPlayer.trackSelectionParameters = params.buildUpon()
            .setTrackTypeDisabled(C.TRACK_TYPE_VIDEO, true)
            .setTrackTypeDisabled(C.TRACK_TYPE_AUDIO, true)
            .build()
        entry.mediaDeferred = true
    }

    private fun releaseDeferredMedia(entry: PlayerEntry) {
        if (!entry.mediaDeferred) {
            return
        }
        entry.mediaDeferred = false
        val exoPlayer = entry.player.exoPlayer ?: return
        // Only undo what deferMedia changed; keep quality / audio-only picks made since.
        val builder = exoPlayer.trackSelectionParameters.buildUpon()
        if (entry.restoreVideoTrack) {
            builder.setTrackTypeDisabled(C.TRACK_TYPE_VIDEO, false)
        }
        if (entry.restoreAudioTrack) {
            builder.setTrackTypeDisabled(C.TRACK_TYPE_AUDIO, false)
        }
        exoPlayer.trackSelectionParameters = builder.build()
    }

    /** Called before `play()` from Flutter, in case the listener is not attached yet. */
    fun releaseDeferredMedia(playerId: Long) {
        players[playerId]?.let { releaseDeferredMedia(it) }
    }

    fun dispose(playerId: Long) {
        val entry = players.remove(playerId) ?: return
        KinescopeClientWatermark.unregister(entry.player)
        KinescopeChromeSupport.unregister(entry.player)
        chromeRefreshListeners.remove(playerId)
        viewHideHandlers.remove(playerId)
        fullscreenExitHandlers.remove(playerId)
        fullscreenEnterHandlers.remove(playerId)
        mainHandler.removeCallbacks(entry.timeUpdateRunnable)
        entry.player.exoPlayer?.removeListener(entry.listener)
        entry.playerView?.let { view ->
            KinescopeVideoSurfaceHelper.teardown(view, entry.player)
            entry.playerView = null
        }
        entry.player.release()
    }

    fun disposeAll() {
        players.keys.toList().forEach { dispose(it) }
    }

    private fun getEntry(playerId: Long): PlayerEntry =
        players[playerId] ?: throw IllegalStateException("No player for id $playerId")

    private fun emit(playerId: Long, payload: Map<String, Any?>) {
        mainHandler.post {
            eventSink(payload + mapOf("playerId" to playerId))
        }
    }

    private fun statusEvent(status: String): Map<String, Any?> =
        mapOf("type" to "status", "status" to status)

    private fun notifyChromeRefreshed(playerId: Long) {
        chromeRefreshListeners[playerId]?.invoke()
    }

    companion object {
        private const val TIME_UPDATE_INTERVAL_MS = 500L
        private const val LISTENER_ATTACH_RETRY_MS = 50L
        private const val LISTENER_ATTACH_MAX_ATTEMPTS = 40
    }
}
