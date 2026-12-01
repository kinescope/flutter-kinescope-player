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

const _scheme = 'https';
const _kinescopeUri = 'kinescope.io';

class UriBuilder {
  static Uri buildVideoUri({
    required String videoId,
    String? drmAuthToken,
  }) {
    final token = drmAuthToken?.trim();
    final hasToken = token != null && token.isNotEmpty;
    return Uri(
      scheme: _scheme,
      host: _kinescopeUri,
      pathSegments: [videoId],
      queryParameters: hasToken ? {'drmauthtoken': token} : null,
    );
  }

  static int? parameterSeekTo(
    PlayerParameters args,
  ) {
    return args.t;
  }

  static Map<String, Object>? parametersToUI(PlayerParameters args,
      {bool escape = true}) {
    final escapeChar = escape ? '"' : '';
    final uiMap = {
      // if (args.t != null) 't': '${args.t}',
      if (args.header != null) 'header': '${args.header}',
      if (args.transparent != null) 'transparent': '${args.transparent}',
      if (args.speedbtn != null) 'playbackRateButton': '${args.speedbtn}',
      if (args.controls != null) 'controls': '${args.controls}',
      if (args.disableFiles != null) 'disableFiles': '${args.disableFiles}',
      'watermark': {
        if (args.watermark.mode != null)
          'mode': '$escapeChar${args.watermark.mode}$escapeChar',
        if (args.watermark.text != null)
          'text': '$escapeChar${args.watermark.text}$escapeChar',
        if (args.watermark.scale != null) 'scale': '${args.watermark.scale}',
        if (args.watermark.displayTimeout != null)
          'displayTimeout': _displayTimeout(args.watermark.displayTimeout!),
        if (args.watermark.color != null)
          'color': '$escapeChar${args.watermark.color}$escapeChar',
      },
    };

    return uiMap.isNotEmpty ? uiMap : null;
  }

  /// A number when show and hide times are equal, else `{visible, hidden}`.
  static Object _displayTimeout(WatermarkDisplayTimeout timeout) {
    if (timeout.visible == timeout.hidden) {
      return '${timeout.visible}';
    }
    return {
      'visible': '${timeout.visible}',
      'hidden': '${timeout.hidden}',
    };
  }

  static Map<String, Object>? parametersToBehavior(
    PlayerParameters args,
  ) {
    final behaviorMap = {
      if (args.autofocus != null) 'autoFocus': '${args.autofocus}',
      if (args.autoplay != null) 'autoPlay': '${args.autoplay}',
      if (args.autopause != null) 'autoPause': '${args.autopause}',
      if (args.muted != null) 'muted': '${args.muted}',
      if (args.loop != null) 'loop': '${args.loop}',
      if (args.playsinline != null) 'playsInline': '${args.playsinline}',
      if (args.preload != null) 'preload': '${args.preload}',
      if (args.texttrack != null) 'textTrack': '${args.texttrack}',
      if (args.dnt != null) 'doNotTrack': '${args.dnt}',
      if (args.background != null) 'background': '${args.background}',
    };

    return behaviorMap.isNotEmpty ? behaviorMap : null;
  }
}
