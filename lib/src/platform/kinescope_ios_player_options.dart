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

import 'package:flutter_kinescope_sdk/src/data/player_parameters.dart';
import 'package:flutter_kinescope_sdk/src/platform/kinescope_player_options.dart';

/// Options for the iOS native player (KinescopeSDK 1.0.8).
///
/// The shared native map plus the web embed parameters KinescopeSDK 1.0.4
/// supports natively. Kept apart from [kinescopePlayerOptionsMap] so the
/// Android options stay as they are.
Map<String, dynamic> kinescopeIosPlayerOptionsMap(PlayerParameters parameters) {
  final options = kinescopePlayerOptionsMap(parameters);

  void putBool(String key, bool? value) {
    if (value != null) {
      options[key] = value;
    }
  }

  void putString(String key, String? value) {
    final trimmed = value?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      options[key] = trimmed;
    }
  }

  putBool('dnt', parameters.dnt);
  putBool('autopause', parameters.autopause);
  putBool('background', parameters.background);
  putBool('autofocus', parameters.autofocus);
  putBool('header', parameters.header);
  putBool('transparent', parameters.transparent);
  putString('externalId', parameters.externalId);
  putString('baseUrl', parameters.baseUrl);
  putString('userAgent', parameters.userAgent);
  putBool('preload', parameters.preload);
  putBool('allowsBackgroundPlayback', parameters.allowsBackgroundPlayback);
  putBool('fullscreenOnRotate', parameters.fullscreenOnRotate);
  putBool('nowPlaying', parameters.nowPlaying);
  putBool('showPlayPauseButton', parameters.showPlayPauseButton);
  putBool('showTimeline', parameters.showSeekBar);
  putBool('showTimeIndicator', parameters.showTime);
  putBool('showOptionsButton', parameters.showOptionsButton);
  putBool('showFullscreenButton', parameters.showFullscreenButton);
  putBool('showChaptersButton', parameters.showChaptersButton);
  putBool('showSubtitlesButton', parameters.showSubtitlesButton);
  putBool('disableFiles', parameters.disableFiles);
  putBool('keepScreenOn', parameters.keepScreenOn);
  putBool('showPoster', parameters.showPoster);
  putBool('showPosterOnVideoChange', parameters.showPosterOnVideoChange);
  putBool('animateFullscreen', parameters.animateFullscreen);
  final collapse = parameters.optionsCollapseTimeout;
  if (collapse != null) {
    options['optionsCollapseTimeoutMs'] = collapse.inMilliseconds;
  }
  final controlsHide = parameters.controlsHideTimeout;
  if (controlsHide != null) {
    options['controlsHideTimeoutMs'] = controlsHide.inMilliseconds;
  }
  putBool('keyboardShortcuts', parameters.keyboardShortcuts);
  final maxVideoHeight = parameters.maxVideoHeight;
  if (maxVideoHeight != null && maxVideoHeight > 0) {
    options['maxVideoHeight'] = maxVideoHeight;
  }
  putString('defaultPosterAsset', parameters.defaultPosterAsset);
  putString('liveAwaitingCoverAsset', parameters.liveAwaitingCoverAsset);

  final accentColor = parameters.accentColor;
  if (accentColor != null) {
    options['accentColor'] = accentColor.toARGB32();
  }

  final t = parameters.t;
  if (t != null && t > 0) {
    options['t'] = t;
  }

  return options;
}
