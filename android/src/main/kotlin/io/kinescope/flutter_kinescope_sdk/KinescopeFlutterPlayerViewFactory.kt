package io.kinescope.flutter_kinescope_sdk

import androidx.media3.common.util.UnstableApi
import io.kinescope.sdk.view.KinescopePlayerView

/**
 * - Inline [PlatformView]: TextureView (smooth with hybrid composition), or SurfaceView
 *   when [secureSurface] — Widevine with the secure decoder (protected HLS / live, native
 *   0.1.23+) draws only into a SurfaceView; a TextureView stays black while audio plays.
 * - Fullscreen Activity overlay: SurfaceView (matches kotlin-kinescope-player stand).
 * - PiP Activity overlay: TextureView — SurfaceView intermittently draws black under Flutter
 *   / PiP composition while audio keeps playing.
 */
@OptIn(UnstableApi::class)
internal object KinescopeFlutterPlayerViewFactory {
    fun createInline(
        context: android.content.Context,
        secureSurface: Boolean = false,
    ): KinescopePlayerView {
        return KinescopePlayerView(
            context,
            null,
            useTextureSurface = !secureSurface,
        )
    }

    fun createOverlay(context: android.content.Context): KinescopePlayerView {
        return KinescopePlayerView(
            context,
            null,
            useTextureSurface = false,
        )
    }

    fun createPipOverlay(
        context: android.content.Context,
        secureSurface: Boolean = false,
    ): KinescopePlayerView {
        return KinescopePlayerView(
            context,
            null,
            useTextureSurface = !secureSurface,
        )
    }

    @Deprecated("Use createInline or createOverlay", ReplaceWith("createInline(context)"))
    fun create(context: android.content.Context): KinescopePlayerView = createInline(context)
}
