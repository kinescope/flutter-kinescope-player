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

import 'package:flutter/material.dart';
import 'package:flutter_kinescope_sdk/flutter_kinescope_sdk.dart';
import 'package:flutter_kinescope_sdk_example/kinescope_demo_config.dart';
import 'package:flutter_kinescope_sdk_example/theme/demo_theme.dart';
import 'package:flutter_kinescope_sdk_example/widgets/demo_widgets.dart';

/// Player options — Flutter counterpart of `CustomPlayerActivity` in the native
/// demo. Options are applied when the player is created, so **Apply**
/// recreates the player with the current toggles.
class CustomPlayerPage extends StatefulWidget {
  const CustomPlayerPage({Key? key}) : super(key: key);

  @override
  State<CustomPlayerPage> createState() => _CustomPlayerPageState();
}

enum _WatermarkMode { off, random, stripes }

class _CustomPlayerPageState extends State<CustomPlayerPage> {
  static const _accentColors = <String, Color?>{
    'Default': null,
    'Orange': Color(0xFFFF5722),
    'Green': Color(0xFF2EB872),
    'Pink': Color(0xFFE91E63),
  };

  // Playback
  bool _autoplay = true;
  bool _muted = false;
  bool _loop = false;
  bool _controls = true;
  bool _preload = true;

  // Features
  bool _fullscreenButton = true;
  bool _fullscreenOnRotate = false;
  bool _chaptersButton = true;
  bool _playbackSpeed = true;
  bool _header = true;
  String _accent = 'Default';
  _WatermarkMode _watermark = _WatermarkMode.off;

  late KinescopePlayerController _controller;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _controller = _createController();
  }

  KinescopePlayerController _createController() {
    return KinescopePlayerController(
      KinescopeDemoConfig.defaultVideoId,
      parameters: PlayerParameters(
        autoplay: _autoplay,
        muted: _muted,
        loop: _loop,
        controls: _controls,
        preload: _preload,
        showFullscreenButton: _fullscreenButton,
        fullscreenOnRotate: _fullscreenOnRotate,
        showChaptersButton: _chaptersButton,
        speedbtn: _playbackSpeed,
        header: _header,
        accentColor: _accentColors[_accent],
        watermark: switch (_watermark) {
          _WatermarkMode.off => const WatermarkParameters(),
          _WatermarkMode.random =>
            const WatermarkParameters(mode: 'random', text: 'Kinescope demo'),
          _WatermarkMode.stripes =>
            const WatermarkParameters(mode: 'stripes', text: 'Kinescope demo'),
        },
      ),
    );
  }

  void _apply() {
    setState(() {
      _generation++;
      _controller = _createController();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom Player')),
      body: Column(
        children: [
          // A new key recreates the native player with the new options.
          KinescopePlayer(
            key: ValueKey(_generation),
            controller: _controller,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                const DemoMenuSectionHeader('Playback'),
                _toggle('Autoplay', _autoplay, (v) => _autoplay = v),
                _toggle('Muted', _muted, (v) => _muted = v),
                _toggle('Loop', _loop, (v) => _loop = v),
                _toggle('Controls', _controls, (v) => _controls = v),
                _toggle(
                  'Preload',
                  _preload,
                  (v) => _preload = v,
                  subtitle: 'Off: only metadata until the first play',
                ),
                const DemoMenuSectionHeader('Features'),
                _toggle(
                  'Fullscreen button',
                  _fullscreenButton,
                  (v) => _fullscreenButton = v,
                ),
                _toggle(
                  'Fullscreen on rotate',
                  _fullscreenOnRotate,
                  (v) => _fullscreenOnRotate = v,
                ),
                _toggle('Chapters', _chaptersButton, (v) => _chaptersButton = v),
                _toggle(
                  'Playback speed',
                  _playbackSpeed,
                  (v) => _playbackSpeed = v,
                ),
                _toggle('Title over video', _header, (v) => _header = v),
                const DemoMenuSectionHeader('Accent color'),
                _choice(
                  _accentColors.keys.toList(),
                  _accent,
                  (v) => _accent = v,
                ),
                const DemoMenuSectionHeader('Watermark'),
                _choice(
                  const ['Off', 'Random', 'Stripes'],
                  switch (_watermark) {
                    _WatermarkMode.off => 'Off',
                    _WatermarkMode.random => 'Random',
                    _WatermarkMode.stripes => 'Stripes',
                  },
                  (v) => _watermark = switch (v) {
                    'Random' => _WatermarkMode.random,
                    'Stripes' => _WatermarkMode.stripes,
                    _ => _WatermarkMode.off,
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: DemoTheme.accentButtonStyle(),
                  onPressed: _apply,
                  child: const Text('Apply'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    foregroundColor: DemoTheme.kinescopePrimary,
                  ),
                  onPressed: _controller.enterFullscreen,
                  child: const Text('Enter fullscreen from code'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggle(
    String title,
    bool value,
    void Function(bool) onChanged, {
    String? subtitle,
  }) {
    return DemoMenuCard(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
      onTap: () => setState(() => onChanged(!value)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: DemoTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: DemoTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: (v) => setState(() => onChanged(v)),
          ),
        ],
      ),
    );
  }

  Widget _choice(
    List<String> options,
    String selected,
    void Function(String) onSelected,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final option in options)
            ChoiceChip(
              label: Text(option),
              selected: option == selected,
              selectedColor: DemoTheme.badgeBackground,
              onSelected: (_) => setState(() => onSelected(option)),
            ),
        ],
      ),
    );
  }
}
