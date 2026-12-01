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
import 'package:flutter/services.dart';

/// Versions of the plugin and of the native player under it.
abstract final class KinescopeSdkInfo {
  /// `flutter_kinescope_sdk` version. Keep in sync with `pubspec.yaml`.
  static const pluginVersion = '0.2.7';

  static const _methodChannel = MethodChannel('flutter_kinescope_sdk');

  /// `kotlin-kinescope-player` version on Android, `KinescopeSDK` version on iOS,
  /// `null` on Web.
  static Future<String?> nativeSdkVersion() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return null;
    }
    try {
      return await _methodChannel.invokeMethod<String>('getNativeSdkVersion');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
