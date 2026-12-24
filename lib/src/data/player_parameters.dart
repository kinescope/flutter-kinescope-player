// Copyright (c) 2021-present, Kinescope
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';

/// Initial Kinescope player parameters
/// see https://player.kinescope.io/latest/docs/iframe/IframeRegular.html
@immutable
class PlayerParameters {
  final bool? autofocus;
  final bool? autoplay;
  final bool? autopause;
  final bool? muted;
  final bool? loop;
  final bool? playsinline;
  /// `false`: load only metadata (duration, poster) until the first play.
  ///
  /// Android: video and audio are not downloaded before play; ignored with `autoplay`.
  /// iOS: `true` buffers ahead (`auto`), `false` keeps a short buffer (`none`).
  final bool? preload;
  final bool? texttrack;
  final bool? dnt;
  final bool? background;
  final int? t;
  final bool? transparent;
  final bool? speedbtn;
  final bool? header;
  final bool? controls;
  final bool? disableFiles;
  final WatermarkParameters watermark;
  final void Function()? onEnterFullScreen;
  final void Function()? onExitFullScreen;
  final void Function()? onEnterPictureInPicture;
  final void Function()? onExitPictureInPicture;

  /// Called when the caption search opens over the player, so the app can hide
  /// its own buttons drawn over the video. iOS only (KinescopeSDK 1.0.7+).
  final void Function()? onCaptionSearchOpened;

  /// Called when the caption search closes. iOS only (KinescopeSDK 1.0.7+).
  final void Function()? onCaptionSearchClosed;

  /// Sets the user-agent.
  final String? userAgent;
  final String? externalId;
  final String? baseUrl;

  /// Authorization Backend token (`drmauthtoken`) for DRM-protected videos.
  ///
  /// Android and iOS: applied to native player options before `loadVideo`.
  /// Web: appended as `?drmauthtoken=` on the embed video URL.
  final String? drmAuthToken;

  /// Whether to show the built-in default poster when metadata has no poster URL.
  ///
  /// Android (kotlin-kinescope-player 0.1.5+) and iOS (KinescopeSDK 1.0.4+). Default is `true`.
  final bool? showDefaultPoster;

  /// `false`: no poster at all — neither the video poster nor the default one.
  /// The player stays black until the first frame, also when
  /// `KinescopePlayerController.load` switches to another video.
  /// Android: default is `true`. iOS (KinescopeSDK 1.0.7+): default is `false`.
  final bool? showPoster;

  /// HTTP `Referer` for metadata / DRM requests when the video has **domain restrictions**.
  ///
  /// Android and iOS: applied before `loadVideo` (iOS sets it on `KinescopeConfig`).
  /// Must match a domain allow-listed in the Kinescope dashboard
  /// (default native referer is `https://kinescope.io/`).
  /// This does not open embedding on other sites.
  final String? referer;

  /// Enter fullscreen when the device is turned to landscape (landscape videos only)
  /// and exit when it is turned back to portrait. Respects the system auto-rotate lock.
  ///
  /// Android and iOS: `null` (default) — only while the fullscreen button is
  /// shown; `true` — whether or not the button is shown; `false` — never.
  /// Turning back to portrait always leaves fullscreen.
  final bool? fullscreenOnRotate;

  /// Live: built-in cover until a scheduled broadcast starts.
  ///
  /// Android native only. Default is `false`.
  final bool? showLiveAwaitingCover;

  /// Accent colour of the native player: played part of the timeline and scrubber.
  ///
  /// Android and iOS (on iOS also the play button background).
  /// Default is the Kinescope brand colour.
  final Color? accentColor;

  /// Per-element visibility of the native player chrome (Android and iOS).
  ///
  /// `null` keeps the default derived from [controls]. `controls: false` still hides
  /// the whole chrome, these flags only hide single elements when controls are on.
  final bool? showPlayPauseButton;
  final bool? showSeekBar;

  /// Current time / duration. In the narrow inline layout the native player always
  /// shows time while controls are on; the flag applies to the wide and fullscreen layouts.
  final bool? showTime;
  final bool? showOptionsButton;

  /// Hides the fullscreen button. `KinescopePlayerController.enterFullscreen()` still works.
  final bool? showFullscreenButton;
  final bool? showChaptersButton;

  /// CC button. By default it is shown only when [texttrack] is `true`.
  final bool? showSubtitlesButton;

  /// How long the controls (seek bar, time, buttons) stay on screen after the
  /// last touch while the video plays. `null`: 3 seconds. [Duration.zero]: never
  /// hide on their own. Before the first play and on pause they stay visible.
  ///
  /// Android and iOS.
  final Duration? controlsHideTimeout;

  /// Keep the sound playing when the app goes to the background.
  ///
  /// iOS only (KinescopeSDK 1.0.4+). The plugin switches the audio session to
  /// the `playback` category; the app needs `audio` in `UIBackgroundModes`.
  final bool? allowsBackgroundPlayback;

  /// Show the video on the Lock Screen and in Control Center, with play, pause,
  /// ±10 s and scrubbing. Turn it on for one player at a time.
  ///
  /// iOS only. Needs `audio` in `UIBackgroundModes`, like [allowsBackgroundPlayback].
  final bool? nowPlaying;

  /// Flutter asset (for example `assets/poster.png`) shown in place of the
  /// built-in poster when the video has none or it fails to load.
  /// Ignored when [showDefaultPoster] is `false`.
  ///
  /// iOS only (KinescopeSDK 1.0.4+). Declare the asset in the app `pubspec.yaml`.
  final String? defaultPosterAsset;

  /// Flutter asset shown while a live broadcast has not started, in place of
  /// the built-in cover.
  ///
  /// iOS only (KinescopeSDK 1.0.4+). Declare the asset in the app `pubspec.yaml`.
  final String? liveAwaitingCoverAsset;

  /// Keep the screen on while the player is on screen: playing, paused,
  /// buffering, or showing the cover before a live broadcast starts.
  /// The previous screen-lock setting comes back when the player is closed.
  ///
  /// iOS only. Without it iOS keeps the screen on only while video is playing.
  final bool? keepScreenOn;

  /// When `controller.load()` puts the next video into the same player:
  /// `true` shows the new video's poster while it loads, `false` (default)
  /// keeps the view black until its first frame.
  ///
  /// iOS only (KinescopeSDK 1.0.7+).
  final bool? showPosterOnVideoChange;

  /// Animate fullscreen: the video grows from its place on the page and
  /// shrinks back, turning a quarter for a landscape video. Default is `true`;
  /// `false` switches at once.
  ///
  /// iOS only (KinescopeSDK 1.0.7+). The turn needs the app orientation mask
  /// to follow the top controller; the plugin sets that up, see `doc/ios-native.md`.
  final bool? animateFullscreen;

  /// How long the buttons opened with "…" stay open without a tap before they
  /// fold back. Default is 5 seconds. [Duration.zero] keeps them open until
  /// "…" is tapped again.
  ///
  /// iOS only (KinescopeSDK 1.0.7+).
  final Duration? optionsCollapseTimeout;

  /// Hardware keyboard (iPad, Mac, a keyboard paired with an iPhone): space
  /// plays or pauses, the left and right arrows seek 10 seconds. Default is
  /// `true`.
  ///
  /// iOS only.
  final bool? keyboardShortcuts;

  /// Preferred top quality, as a picture height in pixels (for example `720`).
  /// Automatic quality stays at or below it. Not a hard limit: a video whose
  /// only rendition is larger still plays.
  ///
  /// iOS only.
  final int? maxVideoHeight;

  const PlayerParameters({
    this.autofocus,
    this.autoplay,
    this.autopause,
    this.muted,
    this.loop,
    this.playsinline,
    this.preload,
    this.texttrack,
    this.dnt,
    this.background,
    this.t,
    this.transparent,
    this.speedbtn,
    this.header,
    this.controls,
    this.userAgent,
    this.externalId,
    this.baseUrl,
    this.drmAuthToken,
    this.showDefaultPoster,
    this.showPoster,
    this.referer,
    this.fullscreenOnRotate,
    this.showLiveAwaitingCover,
    this.accentColor,
    this.showPlayPauseButton,
    this.showSeekBar,
    this.showTime,
    this.showOptionsButton,
    this.showFullscreenButton,
    this.showChaptersButton,
    this.showSubtitlesButton,
    this.controlsHideTimeout,
    this.allowsBackgroundPlayback,
    this.nowPlaying,
    this.defaultPosterAsset,
    this.liveAwaitingCoverAsset,
    this.keepScreenOn,
    this.showPosterOnVideoChange,
    this.animateFullscreen,
    this.optionsCollapseTimeout,
    this.keyboardShortcuts,
    this.maxVideoHeight,
    this.disableFiles,
    this.watermark = const WatermarkParameters(),
    this.onEnterFullScreen,
    this.onExitFullScreen,
    this.onEnterPictureInPicture,
    this.onExitPictureInPicture,
    this.onCaptionSearchOpened,
    this.onCaptionSearchClosed,
  });
}

/// Watermark over the video. The same fields as the watermark of a Kinescope
/// player template (`sdk.watermark` in the video metadata).
///
/// - Android: the plugin draws it over the picture (inline, fullscreen, PiP,
///   offline) with all its fields, the same way kotlin-kinescope-player draws
///   the watermark configured in Kinescope. Both are shown when both are set.
/// - iOS: KinescopeSDK draws the watermark configured in Kinescope, with all
///   its fields. These values are not used: KinescopeSDK has no API to set a
///   watermark from code.
/// - Web: passed to the embed.
class WatermarkParameters {
  /// Watermark text. Empty, blank or `null`: no watermark.
  final String? text;

  /// `random` (default) moves the text around the frame every 6 seconds;
  /// `stripes` draws diagonal rows over the whole frame.
  final String? mode;

  /// Text width as a share of the frame width. Default is `0.25`.
  final double? scale;

  /// Blinking: how long the text is shown and hidden. `null`: always shown.
  final WatermarkDisplayTimeout? displayTimeout;

  /// CSS colour `#RGB`, `#RGBA`, `#RRGGBB` or `#RRGGBBAA`.
  /// Default is white at 40% opacity.
  final String? color;

  const WatermarkParameters({
    this.text,
    this.mode,
    this.scale,
    this.displayTimeout,
    this.color,
  });

  /// `false` when [text] is empty, blank or `null`.
  bool get hasText => text?.trim().isNotEmpty ?? false;
}

/// Watermark blinking, in milliseconds. The same as `display_timeout` of the
/// Kinescope watermark: a number (same show and hide time) or `{visible, hidden}`.
class WatermarkDisplayTimeout {
  /// How long the text is shown, ms.
  final int visible;

  /// How long the text is hidden, ms.
  final int hidden;

  const WatermarkDisplayTimeout({required this.visible, required this.hidden});

  /// The same show and hide time, like a number in `display_timeout`.
  const WatermarkDisplayTimeout.both(int milliseconds)
      : visible = milliseconds,
        hidden = milliseconds;
}
