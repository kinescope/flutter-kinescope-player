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
import 'package:flutter_kinescope_sdk/flutter_kinescope_sdk.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Demo app settings and sample content IDs — same as `KinescopeDemoConfig`
/// in the kotlin-kinescope-player demo app.
///
/// The Kinescope API token is not stored in the code: enter it on the main
/// screen. It is saved on the device only.
abstract final class KinescopeDemoConfig {
  static const _prefToken = 'kinescope_demo_api_token';

  static String _apiKey = '';

  /// Current token; screens listen to it and reload when it changes.
  static final ValueNotifier<String> apiKeyNotifier = ValueNotifier('');

  /// Kinescope API token (offline downloads, DRM license URLs).
  /// Empty until the user enters it on the main screen.
  static String get apiKey => _apiKey;

  static bool get hasApiKey => _apiKey.isNotEmpty;

  /// Reads the saved token. Called once from `main`.
  static Future<void> loadApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    _apiKey = prefs.getString(_prefToken)?.trim() ?? '';
    apiKeyNotifier.value = _apiKey;
  }

  /// Saves the token entered by the user (blank value clears it) and passes
  /// it to the plugin.
  static Future<void> saveApiKey(String value) async {
    _apiKey = value.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefToken, _apiKey);
    // Also clears the token in the plugin when it is removed.
    await KinescopeOfflineDownload.instance.setApiKey(_apiKey);
    apiKeyNotifier.value = _apiKey;
  }

  /// Offline downloads and the account catalog: Android and iOS.
  static bool get offlineSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Default VOD — Player and Custom Player screens.
  static const defaultVideoId = 'sEsxJQ7Hi4QLWwbmZEFfgz';

  /// Widevine-protected VOD — DRM screen.
  static const drmVideoId = 'eNWM8F6wbVTVa8fBeR66y6';

  /// Video with subtitles — Subtitles screen.
  static const subtitlesVideoId = '4CCHqgs4MkL33akyL7jJtS';

  /// Video with chapters — Chapters screen.
  static const chaptersVideoId = 'mMLazQrkPgThuhB7kkzQ69';

  /// Default live stream ID when the Live input is empty.
  static const defaultLiveId = 'aLJgR9TJfe2EUBejpH5Fuo';
}
