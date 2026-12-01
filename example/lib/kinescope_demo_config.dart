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

import 'package:shared_preferences/shared_preferences.dart';

/// Demo app settings — same role as `KinescopeDemoConfig` in the native demo apps.
abstract class KinescopeDemoConfig {
  /// Default API token. Override at build time with
  /// `--dart-define=KINESCOPE_API_KEY=...` or enter a key on the home screen.
  static const defaultApiKey = String.fromEnvironment(
    'KINESCOPE_API_KEY',
    defaultValue: 'bc50167b-e868-47e4-a55c-07208ef15b22',
  );

  /// Shown in the home screen footer.
  static const pluginVersion = '0.2.6';
  static const iosSdkVersion = '1.0.5';

  static const _apiKeyPref = 'kinescope_demo_api_key';

  static String? _apiKey;

  /// Key typed on the device, or [defaultApiKey].
  static String? get apiKey {
    final key = _apiKey ?? defaultApiKey;
    return key.trim().isEmpty ? null : key.trim();
  }

  static bool get hasApiKey => apiKey != null;

  /// `true` when the key was entered on the device, not taken from the build.
  static bool get isKeyFromDevice => _apiKey != null;

  /// Reads the key saved on the device. Call once before `runApp`.
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _apiKey = prefs.getString(_apiKeyPref);
  }

  /// Saves the key on this device only. `null` or blank goes back to [defaultApiKey].
  static Future<void> save(String? key) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = key?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      _apiKey = null;
      await prefs.remove(_apiKeyPref);
    } else {
      _apiKey = trimmed;
      await prefs.setString(_apiKeyPref, trimmed);
    }
  }
}

/// Stand videos, the same ids as the native demo apps.
abstract class DemoSamples {
  static const player = 'sEsxJQ7Hi4QLWwbmZEFfgz';
  static const subtitles = '4CCHqgs4MkL33akyL7jJtS';
  static const chapters = 'mMLazQrkPgThuhB7kkzQ69';
  static const drm = 'eNWM8F6wbVTVa8fBeR66y6';
}
