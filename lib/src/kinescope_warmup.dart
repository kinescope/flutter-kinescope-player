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

import 'package:flutter/foundation.dart';
import 'package:flutter_kinescope_sdk/src/platform/kinescope_android_bridge.dart';

/// Pays the one-time native start-up cost before the first player opens.
///
/// The first player after an install starts the iOS media services, decodes
/// the player images and builds the native chrome. Call [start] once the app
/// shows its first frame (for example from a post-frame callback on the home
/// screen), so that work happens while the user looks at the menu, not on the
/// first tap. Playback does not start.
///
/// iOS only (KinescopeSDK). Does nothing on Android and Web.
abstract final class KinescopeWarmup {
  static bool _started = false;

  static Future<void> start() async {
    if (_started || kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    _started = true;
    await KinescopeAndroidBridge.instance.warmUp();
  }
}
