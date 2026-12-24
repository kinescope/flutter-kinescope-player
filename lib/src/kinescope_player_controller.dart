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

import 'dart:async';
import 'package:flutter_kinescope_sdk/src/data/player_error.dart';
import 'package:flutter_kinescope_sdk/src/data/player_parameters.dart';
import 'package:flutter_kinescope_sdk/src/data/player_status.dart';
import 'package:flutter_kinescope_sdk/src/data/player_time_update.dart';
import 'package:flutter_kinescope_sdk/src/player/kinescope_player_navigation.dart';

/// Controls a Kinescope player, and provides status updates using [status] stream.
///
/// The video is displayed in a Flutter app by creating a `KinescopePlayer` widget.
class KinescopePlayerController {
  String _videoId;
  Duration? _startPosition;

  /// Initial `KinescopePlayer` parameters.
  final PlayerParameters parameters;

  /// StreamController for [status] stream.
  final statusController = StreamController<KinescopePlayerStatus>();

  /// Controller to communicate with WebView.
  late ControllerProxy controllerProxy = ControllerProxy();

  /// [Stream], that provides current player status
  Stream<KinescopePlayerStatus> get status => statusController.stream;

  /// Currently playing video id
  String get videoId => _videoId;

  /// Start position passed to the last [load], `null` when none was set.
  Duration? get startPosition => _startPosition;

  /// StreamController for timeUpdate stream.
  final StreamController<KinescopePlayerTimeUpdate> timeUpdateController =
      StreamController<KinescopePlayerTimeUpdate>.broadcast();

  // [Stream] that provides current time of the video
  Stream<KinescopePlayerTimeUpdate> get timeUpdateStream =>
      timeUpdateController.stream;

  /// StreamController for [errors] stream.
  final StreamController<KinescopePlayerError> errorController =
      StreamController<KinescopePlayerError>.broadcast();

  /// Errors of the native player: the video could not be loaded, or protected
  /// live is not supported on this device. Android only for now.
  Stream<KinescopePlayerError> get errors => errorController.stream;

  KinescopePlayerController(
    /// The video id with which the player initializes.
    String videoId, {
    this.parameters = const PlayerParameters(),
  }) : _videoId = videoId {
    timeUpdateStream;
  }

  /// Loads the video as per the [videoId] provided.
  ///
  /// [startPosition]: where playback starts. The player opens the video right
  /// there instead of loading the beginning and seeking, so switching videos
  /// (DRM ones too) is faster. `null`: from the start, or [PlayerParameters.t].
  /// Ignored for live. Android only for now; iOS and Web load from the start.
  ///
  /// The [status] stream gets [KinescopePlayerStatus.ready] once the video is
  /// ready, also when it starts playing right away (then `playing` follows).
  void load(String videoId, {Duration? startPosition}) {
    statusController.sink.add(KinescopePlayerStatus.unknown);
    _videoId = videoId;
    _startPosition = startPosition;
    controllerProxy.loadVideo(videoId, startPosition: startPosition);
  }

  /// Plays the video.
  void play() {
    controllerProxy.play();
  }

  /// Pauses the video.
  void pause() {
    controllerProxy.pause();
  }

  /// Stops the video.
  void stop() {
    controllerProxy.stop();
  }

  /// Get current position.
  Future<Duration> getCurrentTime() async {
    return controllerProxy.getCurrentTime();
  }

  /// Get duration of video.
  Future<Duration> getDuration() async {
    return controllerProxy.getDuration();
  }

  /// Seek to any position.
  void seekTo(Duration duration) {
    controllerProxy.seekTo(duration);
  }

  /// Set volume level
  /// (0..1, where 0 is 0% and 1 is 100%)
  void setVolume(double value) {
    if (value > 0 || value <= 1) {
      controllerProxy.setVolume(value);
    }
  }

  /// Sets the playback speed: `1.0` is normal, `1.5` one and a half times
  /// faster, `0.5` half as fast. Values `<= 0` are ignored. The speed stays for
  /// the next videos loaded with [load]. Android and iOS (the iOS settings
  /// menu offers 0.25–2); does nothing on Web.
  void setPlaybackRate(double rate) {
    if (rate > 0 && rate.isFinite) {
      controllerProxy.setPlaybackRate(rate);
    }
  }

  /// Current playback speed. `1.0` on platforms that do not support it.
  /// Android and iOS; `1.0` on Web.
  Future<double> getPlaybackRate() {
    return controllerProxy.getPlaybackRate();
  }

  /// Mutes the player.
  void mute() {
    controllerProxy.mute();
  }

  /// Unmutes the player.
  void unmute() {
    controllerProxy.unmute();
  }

  /// Opens the player in fullscreen.
  ///
  /// Works with `controls: false` and a hidden fullscreen button.
  /// [PlayerParameters.onEnterFullScreen] is called when fullscreen opens.
  /// Android and iOS. Does nothing on Web.
  void enterFullscreen() {
    controllerProxy.enterFullscreen();
  }

  /// Closes fullscreen. [PlayerParameters.onExitFullScreen] is called.
  /// Android and iOS. Does nothing on Web.
  void exitFullscreen() {
    controllerProxy.exitFullscreen();
  }

  /// Whether the player is currently in fullscreen (Android and iOS).
  bool get isFullscreen => controllerProxy.isFullscreen;

  /// Loads the subtitle list of the current video again without restarting it,
  /// for example after subtitles were added in Kinescope. Returns the track
  /// titles. iOS only (KinescopeSDK 1.0.7+); an empty list on Android and Web.
  Future<List<String>> reloadSubtitles() => controllerProxy.reloadSubtitles();

  /// Qualities of the current video: `auto`, the renditions (`1080p`, `720p`…)
  /// and `audio` when the stream has one. Empty until the video loads.
  /// iOS only; an empty list on Android and Web.
  Future<List<String>> getQualities() async =>
      _strings(await controllerProxy.nativeCall('getQualities'));

  /// The quality in use, in the terms of [getQualities]. iOS only; `null` on
  /// Android and Web.
  Future<String?> getQuality() async {
    final quality = await controllerProxy.nativeCall('getQuality');
    return quality is String ? quality : null;
  }

  /// Selects a quality: `auto`, a height such as `720` or `720p`, or `audio`.
  /// An unknown name falls back to `auto`. iOS only; does nothing on Android and Web.
  void setQuality(String name) {
    controllerProxy.nativeCall('setQuality', {'name': name});
  }

  /// Audio track titles of the current video; empty when it has a single
  /// track. iOS only; an empty list on Android and Web.
  Future<List<String>> getAudioTracks() async =>
      _strings(await controllerProxy.nativeCall('getAudioTracks'));

  /// Selects an audio track by its index in [getAudioTracks]. iOS only; does
  /// nothing on Android and Web.
  void setAudioTrack(int index) {
    controllerProxy.nativeCall('setAudioTrack', {'index': index});
  }

  /// Subtitle track titles of the current video, as the settings menu shows
  /// them. Empty until the video loads. iOS only; an empty list on Android and Web.
  Future<List<String>> getSubtitles() async =>
      _strings(await controllerProxy.nativeCall('getSubtitles'));

  /// Title of the subtitle track that is on, `null` while subtitles are off.
  /// iOS only; `null` on Android and Web.
  Future<String?> getSelectedSubtitle() async {
    final title = await controllerProxy.nativeCall('getSelectedSubtitle');
    return title is String ? title : null;
  }

  /// Turns subtitles on. [track] is a title from [getSubtitles] or a language
  /// code such as `en`; `null` or an unknown track selects the first one. Can
  /// be called before the video loads. iOS only; does nothing on Android and Web.
  void enableSubtitles([String? track]) {
    controllerProxy.nativeCall('enableSubtitles', {'track': track});
  }

  /// Turns subtitles off. iOS only; does nothing on Android and Web.
  void disableSubtitles() {
    controllerProxy.nativeCall('disableSubtitles');
  }

  static List<String> _strings(Object? value) =>
      value is List ? value.whereType<String>().toList() : const <String>[];

  /// Close [statusController] and [timeUpdateController] stream.
  void dispose() {
    statusController.close();
    timeUpdateController.close();
    errorController.close();
  }
}
