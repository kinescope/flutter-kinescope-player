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

/// Error reported by the native player, see `KinescopePlayerController.errors`.
@immutable
class KinescopePlayerError {
  /// Video metadata could not be loaded (network, wrong id, domain restrictions, …).
  static const loadFailed = 'LOAD_FAILED';

  /// Protected HLS (live DRM, Widevine `cbcs`) is not supported on this device.
  /// Android 7.1 (API 25) or newer is needed.
  static const drmNotSupported = 'DRM_NOT_SUPPORTED';

  /// One of [loadFailed], [drmNotSupported].
  final String code;

  /// Message from the native player.
  final String? message;

  const KinescopePlayerError({required this.code, this.message});

  @override
  String toString() => 'KinescopePlayerError($code, $message)';
}
