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

  /// HTTP `Referer` for metadata / DRM requests when the video has **domain restrictions**.
  ///
  /// Android and iOS: applied before `loadVideo` (iOS sets it on `KinescopeConfig`).
  /// Must match a domain allow-listed in the Kinescope dashboard
  /// (default native referer is `https://kinescope.io/`).
  /// This does not open embedding on other sites.
  final String? referer;

  /// Keep the sound playing when the app goes to the background.
  ///
  /// iOS only (KinescopeSDK 1.0.4+). The plugin switches the audio session to
  /// the `playback` category; the app needs `audio` in `UIBackgroundModes`.
  final bool? allowsBackgroundPlayback;

  /// Open fullscreen when the phone turns to landscape, whether or not the
  /// fullscreen button is shown. `false` turns rotation off.
  ///
  /// iOS only (KinescopeSDK 1.0.4+). Unset: rotation follows the fullscreen button.
  final bool? fullscreenOnRotate;

  /// Show the video on the Lock Screen and in Control Center, with play, pause,
  /// ±10 s and scrubbing. Turn it on for one player at a time.
  ///
  /// iOS only. Needs `audio` in `UIBackgroundModes`, like [allowsBackgroundPlayback].
  final bool? nowPlaying;

  /// Show the play/pause button. Default is `true`. Ignored when [controls] is `false`.
  ///
  /// iOS only (KinescopeSDK 1.0.4+).
  final bool? showPlayPauseButton;

  /// Show the seek bar. Default is `true`. Ignored when [controls] is `false`.
  ///
  /// iOS only (KinescopeSDK 1.0.4+).
  final bool? showTimeline;

  /// Show the current time and duration. Default is `true`.
  /// Ignored when [controls] is `false`.
  ///
  /// iOS only (KinescopeSDK 1.0.4+).
  final bool? showTimeIndicator;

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

  /// Show the settings / options buttons. Default is `true`.
  /// Ignored when [controls] is `false`.
  ///
  /// iOS only (KinescopeSDK 1.0.4+).
  final bool? showOptionsButton;

  /// Show the fullscreen button. Default is `true`. Fullscreen still opens
  /// from `KinescopePlayerController.enterFullscreen()` and by rotation.
  ///
  /// iOS only (KinescopeSDK 1.0.4+).
  final bool? showFullscreenButton;

  /// Show the chapters button when the video has chapters. Default is `true`.
  ///
  /// iOS only (KinescopeSDK 1.0.4+).
  final bool? showChaptersButton;

  /// Show the subtitles button when the video has subtitles. Default is `true`.
  ///
  /// iOS only (KinescopeSDK 1.0.4+).
  final bool? showSubtitlesButton;

  /// Keep the screen on while the player is on screen: playing, paused,
  /// buffering, or showing the cover before a live broadcast starts.
  /// The previous screen-lock setting comes back when the player is closed.
  ///
  /// iOS only. Without it iOS keeps the screen on only while video is playing.
  final bool? keepScreenOn;

  /// Seek bar and play button color.
  ///
  /// iOS only (KinescopeSDK `setActiveColor` on the timeline and the
  /// play button background).
  final Color? accentColor;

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
    this.referer,
    this.allowsBackgroundPlayback,
    this.fullscreenOnRotate,
    this.nowPlaying,
    this.showPlayPauseButton,
    this.showTimeline,
    this.showTimeIndicator,
    this.defaultPosterAsset,
    this.liveAwaitingCoverAsset,
    this.showOptionsButton,
    this.showFullscreenButton,
    this.showChaptersButton,
    this.showSubtitlesButton,
    this.accentColor,
    this.keepScreenOn,
    this.disableFiles,
    this.watermark = const WatermarkParameters(),
    this.onEnterFullScreen,
    this.onExitFullScreen,
    this.onEnterPictureInPicture,
    this.onExitPictureInPicture,
  });
}

class WatermarkParameters {
  final String? mode;
  final String? text;
  const WatermarkParameters({this.mode, this.text});
}
