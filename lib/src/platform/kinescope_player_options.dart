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

import 'package:flutter_kinescope_sdk/src/data/player_parameters.dart';

Map<String, dynamic> kinescopePlayerOptionsMap(
  PlayerParameters parameters, {
  bool? autoplay,
}) {
  final options = <String, dynamic>{
    'autoplay': autoplay ?? parameters.autoplay ?? false,
    'muted': parameters.muted ?? false,
    'loop': parameters.loop ?? false,
    'controls': parameters.controls ?? true,
    'playsinline': parameters.playsinline ?? true,
  };

  if (parameters.texttrack != null) {
    options['texttrack'] = parameters.texttrack;
    options['showSubtitles'] = parameters.texttrack;
  }

  final drmAuthToken = parameters.drmAuthToken?.trim();
  if (drmAuthToken != null && drmAuthToken.isNotEmpty) {
    options['drmAuthToken'] = drmAuthToken;
  }

  if (parameters.showDefaultPoster != null) {
    options['showDefaultPoster'] = parameters.showDefaultPoster;
  }

  if (parameters.showPoster != null) {
    options['showPoster'] = parameters.showPoster;
  }

  final referer = parameters.referer?.trim();
  if (referer != null && referer.isNotEmpty) {
    options['referer'] = referer;
  }

  // Web embed parameters applied natively by kotlin-kinescope-player 0.1.21+ / 0.1.22+.
  // Only explicitly set values are sent, so native defaults stay untouched.
  final externalId = parameters.externalId?.trim();
  if (externalId != null && externalId.isNotEmpty) {
    options['externalId'] = externalId;
  }

  final startTime = parameters.t;
  if (startTime != null && startTime > 0) {
    options['startTime'] = startTime;
  }

  final baseUrl = parameters.baseUrl?.trim();
  if (baseUrl != null && baseUrl.isNotEmpty) {
    options['baseUrl'] = baseUrl;
  }

  final userAgent = parameters.userAgent?.trim();
  if (userAgent != null && userAgent.isNotEmpty) {
    options['userAgent'] = userAgent;
  }

  <String, bool?>{
    'dnt': parameters.dnt,
    'autopause': parameters.autopause,
    'header': parameters.header,
    'transparent': parameters.transparent,
    'autofocus': parameters.autofocus,
    'background': parameters.background,
    'disableFiles': parameters.disableFiles,
    'speedbtn': parameters.speedbtn,
    'preload': parameters.preload,
    'fullscreenOnRotate': parameters.fullscreenOnRotate,
    'showLiveAwaitingCover': parameters.showLiveAwaitingCover,
    'showPlayPauseButton': parameters.showPlayPauseButton,
    'showSeekBar': parameters.showSeekBar,
    'showTime': parameters.showTime,
    'showOptionsButton': parameters.showOptionsButton,
    'showFullscreenButton': parameters.showFullscreenButton,
    'showChaptersButton': parameters.showChaptersButton,
    'showSubtitlesButton': parameters.showSubtitlesButton,
  }.forEach((key, value) {
    if (value != null) {
      options[key] = value;
    }
  });

  final watermark = parameters.watermark;
  final watermarkText = watermark.text?.trim();
  if (watermarkText != null && watermarkText.isNotEmpty) {
    final watermarkMode = watermark.mode?.trim();
    final watermarkColor = watermark.color?.trim();
    final scale = watermark.scale;
    final timeout = watermark.displayTimeout;
    options['watermark'] = <String, Object>{
      'text': watermarkText,
      if (watermarkMode != null && watermarkMode.isNotEmpty) 'mode': watermarkMode,
      if (scale != null) 'scale': scale,
      if (timeout != null)
        'displayTimeout': timeout.visible == timeout.hidden
            ? timeout.visible
            : <String, int>{
                'visible': timeout.visible,
                'hidden': timeout.hidden,
              },
      if (watermarkColor != null && watermarkColor.isNotEmpty)
        'color': watermarkColor,
    };
  }

  final controlsHideTimeout = parameters.controlsHideTimeout;
  if (controlsHideTimeout != null && !controlsHideTimeout.isNegative) {
    options['controlsHideTimeoutMs'] = controlsHideTimeout.inMilliseconds;
  }

  final accentColor = parameters.accentColor;
  if (accentColor != null) {
    options['accentColor'] = colorToAndroidHex(accentColor);
  }

  return options;
}

/// `#RRGGBB`, or `#AARRGGBB` when not opaque (Android `Color.parseColor` format).
String colorToAndroidHex(Color color) {
  final argb = color.toARGB32();
  final alpha = (argb >> 24) & 0xFF;
  String hex(int value, int width) =>
      value.toRadixString(16).padLeft(width, '0').toUpperCase();
  return alpha == 0xFF
      ? '#${hex(argb & 0xFFFFFF, 6)}'
      : '#${hex(argb, 8)}';
}
