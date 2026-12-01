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

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinescope_sdk/flutter_kinescope_sdk.dart';
import 'package:flutter_kinescope_sdk_example/kinescope_demo_config.dart';
import 'package:flutter_kinescope_sdk_example/theme/demo_theme.dart';

/// Player switches: controls, hidden elements, accent color, fullscreen from code.
/// The same role as the playback switches of Custom Player in the native demo apps.
/// Parameters are set when the player is created, so Apply builds a new player.
class PlayerOptionsPage extends StatefulWidget {
  const PlayerOptionsPage({Key? key}) : super(key: key);

  @override
  State<PlayerOptionsPage> createState() => _PlayerOptionsPageState();
}

class _PlayerOptionsPageState extends State<PlayerOptionsPage> {
  static const _accents = <String, Color?>{
    'Default': null,
    'Kinescope': DemoTheme.kinescopePrimary,
    'Red': Color(0xFFE53935),
    'Green': Color(0xFF43A047),
  };

  bool _controls = true;
  bool _playPause = true;
  bool _timeline = true;
  bool _timeIndicator = true;
  bool _optionsButton = true;
  bool _fullscreenButton = true;
  bool _header = true;
  bool _fullscreenOnRotate = true;
  bool _autoplay = true;
  bool _loop = false;
  bool _muted = false;
  String _accent = 'Default';

  late KinescopePlayerController _controller = _makeController();
  int _generation = 0;
  var _dirty = false;

  bool get _isIos => !kIsWeb && Platform.isIOS;

  KinescopePlayerController _makeController() {
    return KinescopePlayerController(
      DemoSamples.chapters,
      parameters: PlayerParameters(
        autoplay: _autoplay,
        loop: _loop,
        muted: _muted,
        controls: _controls,
        showPlayPauseButton: _playPause,
        showTimeline: _timeline,
        showTimeIndicator: _timeIndicator,
        showOptionsButton: _optionsButton,
        showFullscreenButton: _fullscreenButton,
        header: _header,
        fullscreenOnRotate: _fullscreenOnRotate,
        accentColor: _accents[_accent],
      ),
    );
  }

  void _apply() {
    setState(() {
      _generation++;
      _controller = _makeController();
      _dirty = false;
    });
  }

  void _set(VoidCallback change) {
    setState(() {
      change();
      _dirty = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Player options')),
      body: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: KinescopePlayer(
              key: ValueKey(_generation),
              controller: _controller,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _isIos ? _controller.enterFullscreen : null,
                  icon: const Icon(Icons.fullscreen),
                  label: const Text('Fullscreen'),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _controller.play,
                  icon: const Icon(Icons.play_arrow),
                ),
                IconButton(
                  onPressed: _controller.pause,
                  icon: const Icon(Icons.pause),
                ),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: DemoTheme.kinescopePrimary,
                  ),
                  onPressed: _dirty ? _apply : null,
                  child: const Text('APPLY'),
                ),
              ],
            ),
          ),
          if (!_isIos)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                'Options marked iOS have no effect on this platform.',
                style: TextStyle(fontSize: 13, color: DemoTheme.secondaryText),
              ),
            ),
          Expanded(
            child: ListView(
              children: [
                _section('Playback'),
                _switch('Autoplay', _autoplay, (v) => _autoplay = v),
                _switch('Loop', _loop, (v) => _loop = v),
                _switch('Muted', _muted, (v) => _muted = v),
                _section('Controls'),
                _switch(
                  'Controls',
                  _controls,
                  (v) => _controls = v,
                  subtitle: 'Off hides everything; drive the player from code',
                ),
                _switch('Play / pause button', _playPause, (v) => _playPause = v,
                    iosOnly: true, enabled: _controls),
                _switch('Seek bar', _timeline, (v) => _timeline = v,
                    iosOnly: true, enabled: _controls),
                _switch('Time', _timeIndicator, (v) => _timeIndicator = v,
                    iosOnly: true, enabled: _controls),
                _switch('Settings button', _optionsButton,
                    (v) => _optionsButton = v,
                    iosOnly: true, enabled: _controls),
                _switch('Fullscreen button', _fullscreenButton,
                    (v) => _fullscreenButton = v,
                    iosOnly: true, enabled: _controls),
                _switch('Title and description', _header, (v) => _header = v,
                    iosOnly: true, enabled: _controls),
                _switch(
                  'Fullscreen on rotate',
                  _fullscreenOnRotate,
                  (v) => _fullscreenOnRotate = v,
                  iosOnly: true,
                ),
                _section('Accent color (iOS)'),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final name in _accents.keys)
                        ChoiceChip(
                          label: Text(name),
                          selected: _accent == name,
                          onSelected: (_) => _set(() => _accent = name),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: DemoTheme.secondaryText,
        ),
      ),
    );
  }

  Widget _switch(
    String title,
    bool value,
    ValueChanged<bool> update, {
    String? subtitle,
    bool iosOnly = false,
    bool enabled = true,
  }) {
    return SwitchListTile(
      dense: true,
      title: Text(iosOnly ? '$title  ·  iOS' : title),
      subtitle: subtitle == null ? null : Text(subtitle),
      value: value,
      activeThumbColor: DemoTheme.kinescopePrimary,
      onChanged: enabled ? (v) => _set(() => update(v)) : null,
    );
  }
}
