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

typedef LoadVideoCallback = void Function(String videoId);
typedef MethodCallback = void Function();
typedef SeekToCallback = void Function(Duration offset);
typedef SetVolumeCallback = void Function(double volume);
typedef GetCurrentTimeCallback = Future<Duration> Function();
typedef GetDurationCallback = Future<Duration> Function();
typedef GetFullscreenCallback = bool Function();
typedef ReloadSubtitlesCallback = Future<List<String>> Function();

/// Calls a native player method by name with extra arguments (the player id
/// is added by the platform player). `null` where the platform has no such call.
typedef NativeCallCallback = Future<Object?> Function(
  String method,
  Map<String, Object?> arguments,
);

class ControllerProxy {
  LoadVideoCallback? _loadVideoCallback;
  MethodCallback? _playCallback;
  MethodCallback? _pauseCallback;
  MethodCallback? _stopCallback;
  MethodCallback? _muteCallback;
  MethodCallback? _unmuteCallback;
  SeekToCallback? _seekToCallback;
  SetVolumeCallback? _setVolumeCallback;
  GetCurrentTimeCallback? _getCurrentTimeCallback;
  GetDurationCallback? _getDurationCallback;
  MethodCallback? _enterFullscreenCallback;
  MethodCallback? _exitFullscreenCallback;
  GetFullscreenCallback? _isFullscreenCallback;
  ReloadSubtitlesCallback? _reloadSubtitlesCallback;
  NativeCallCallback? _nativeCallCallback;

  /// Result of the native call, `null` where the platform does not support it.
  Future<Object?> nativeCall(
    String method, [
    Map<String, Object?> arguments = const <String, Object?>{},
  ]) {
    final callback = _nativeCallCallback;
    if (callback != null) {
      return callback(method, arguments);
    }
    return Future.value();
  }

  // ignore: use_setters_to_change_properties
  void setNativeCallCallback(NativeCallCallback callback) {
    _nativeCallCallback = callback;
  }

  /// Track titles after the reload; empty where the platform has no reload.
  Future<List<String>> reloadSubtitles() {
    final callback = _reloadSubtitlesCallback;
    if (callback != null) {
      return callback();
    }
    return Future.value(const <String>[]);
  }

  // ignore: use_setters_to_change_properties
  void setReloadSubtitlesCallback(ReloadSubtitlesCallback callback) {
    _reloadSubtitlesCallback = callback;
  }

  void enterFullscreen() {
    final callback = _enterFullscreenCallback;
    if (callback != null) {
      callback();
    }
  }

  void exitFullscreen() {
    final callback = _exitFullscreenCallback;
    if (callback != null) {
      callback();
    }
  }

  bool get isFullscreen => _isFullscreenCallback?.call() ?? false;

  void loadVideo(String videoId) {
    final callback = _loadVideoCallback;
    if (callback != null) {
      callback(videoId);
    }
  }

  void play() {
    final callback = _playCallback;
    if (callback != null) {
      callback();
    }
  }

  void pause() {
    final callback = _pauseCallback;
    if (callback != null) {
      callback();
    }
  }

  void stop() {
    final callback = _stopCallback;
    if (callback != null) {
      callback();
    }
  }

  void mute() {
    final callback = _muteCallback;
    if (callback != null) {
      callback();
    }
  }

  void unmute() {
    final callback = _unmuteCallback;
    if (callback != null) {
      callback();
    }
  }

  void seekTo(Duration offset) {
    final callback = _seekToCallback;
    if (callback != null) {
      callback(offset);
    }
  }

  void setVolume(double volume) {
    final callback = _setVolumeCallback;
    if (callback != null) {
      callback(volume);
    }
  }

  Future<Duration> getCurrentTime() {
    final callback = _getCurrentTimeCallback;
    if (callback != null) {
      return callback();
    }
    return Future.value(Duration.zero);
  }

  Future<Duration> getDuration() {
    final callback = _getDurationCallback;
    if (callback != null) {
      return callback();
    }
    return Future.value(Duration.zero);
  }

  Future<void> setLoadVideoCallback(
    LoadVideoCallback loadVideoCallback,
  ) async {
    _loadVideoCallback = loadVideoCallback;
  }

  Future<void> setPlayCallback(
    MethodCallback playCallback,
  ) async {
    _playCallback = playCallback;
  }

  Future<void> setPauseCallback(
    MethodCallback pauseCallback,
  ) async {
    _pauseCallback = pauseCallback;
  }

  Future<void> setStopCallback(
    MethodCallback stopCallback,
  ) async {
    _stopCallback = stopCallback;
  }

  Future<void> setMuteCallback(
    MethodCallback muteCallback,
  ) async {
    _muteCallback = muteCallback;
  }

  Future<void> setUnuteCallback(
    MethodCallback unmuteCallback,
  ) async {
    _unmuteCallback = unmuteCallback;
  }

  Future<void> setSeekToCallback(
    SeekToCallback seekToCallback,
  ) async {
    _seekToCallback = seekToCallback;
  }

  Future<void> setSetVolumeCallback(
    SetVolumeCallback setVolumeCallback,
  ) async {
    _setVolumeCallback = setVolumeCallback;
  }

  Future<void> setGetCurrentTimeCallback(
    GetCurrentTimeCallback getCurrentTimeCallback,
  ) async {
    _getCurrentTimeCallback = getCurrentTimeCallback;
  }

  Future<void> setGetDurationCallback(
    GetDurationCallback getDurationCallback,
  ) async {
    _getDurationCallback = getDurationCallback;
  }

  Future<void> setEnterFullscreenCallback(
    MethodCallback enterFullscreenCallback,
  ) async {
    _enterFullscreenCallback = enterFullscreenCallback;
  }

  Future<void> setExitFullscreenCallback(
    MethodCallback exitFullscreenCallback,
  ) async {
    _exitFullscreenCallback = exitFullscreenCallback;
  }

  Future<void> setIsFullscreenCallback(
    GetFullscreenCallback isFullscreenCallback,
  ) async {
    _isFullscreenCallback = isFullscreenCallback;
  }
}
