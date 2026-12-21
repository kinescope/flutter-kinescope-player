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

import 'package:flutter/material.dart';
import 'package:flutter_kinescope_sdk/flutter_kinescope_sdk.dart';
import 'package:flutter_kinescope_sdk_example/kinescope_demo_config.dart';
import 'package:flutter_kinescope_sdk_example/theme/demo_theme.dart';

/// Test screen for `setPlaybackRate()` and `controlsHideTimeout` (iOS).
///
/// The measured speed compares how far the video moved with the wall clock
/// over the last second, so a rate that the player ignores shows up at once.
/// `controlsHideTimeout` is a creation parameter: picking another value
/// recreates the player and continues from the same position.
class SpeedControlsPage extends StatefulWidget {
  const SpeedControlsPage({Key? key}) : super(key: key);

  @override
  State<SpeedControlsPage> createState() => _SpeedControlsPageState();
}

class _HideOption {
  final String label;
  final Duration? timeout;

  const _HideOption(this.label, this.timeout);
}

class _SpeedControlsPageState extends State<SpeedControlsPage> {
  static const _rates = <double>[0.5, 1, 1.25, 1.5, 2];
  static const _hideOptions = <_HideOption>[
    _HideOption('1 s', Duration(seconds: 1)),
    _HideOption('3 s (default)', null),
    _HideOption('6 s', Duration(seconds: 6)),
    _HideOption('Never', Duration.zero),
  ];

  late KinescopePlayerController _controller;
  int _hideIndex = 1;
  int _generation = 0;
  double _rate = 1;
  double? _reportedRate;
  double? _measuredRate;
  Duration? _lastPosition;
  DateTime? _lastSample;
  Timer? _sampler;

  @override
  void initState() {
    super.initState();
    _controller = _makeController(Duration.zero);
    _sampler = Timer.periodic(const Duration(seconds: 1), (_) => _sample());
  }

  @override
  void dispose() {
    _sampler?.cancel();
    super.dispose();
  }

  KinescopePlayerController _makeController(Duration start) {
    return KinescopePlayerController(
      KinescopeDemoConfig.defaultVideoId,
      parameters: PlayerParameters(
        autoplay: true,
        controlsHideTimeout: _hideOptions[_hideIndex].timeout,
        t: start.inSeconds > 0 ? start.inSeconds : null,
      ),
    );
  }

  Future<void> _sample() async {
    final position = await _controller.getCurrentTime();
    final now = DateTime.now();
    final reported = await _controller.getPlaybackRate();
    final lastPosition = _lastPosition;
    final lastSample = _lastSample;
    _lastPosition = position;
    _lastSample = now;
    if (!mounted) {
      return;
    }
    double? measured;
    if (lastPosition != null && lastSample != null) {
      final wall = now.difference(lastSample).inMilliseconds;
      final moved = (position - lastPosition).inMilliseconds;
      // A seek or a pause makes the reading meaningless for one tick.
      if (wall > 0 && moved >= 0 && moved < wall * 3) {
        measured = moved / wall;
      }
    }
    setState(() {
      _reportedRate = reported;
      _measuredRate = measured;
    });
  }

  void _setRate(double rate) {
    _controller.setPlaybackRate(rate);
    setState(() => _rate = rate);
  }

  Future<void> _setHide(int index) async {
    if (index == _hideIndex) {
      return;
    }
    final position = await _controller.getCurrentTime();
    if (!mounted) {
      return;
    }
    setState(() {
      _hideIndex = index;
      _generation++;
      _controller = _makeController(position);
      _lastPosition = null;
      _lastSample = null;
      _measuredRate = null;
    });
    // The new player starts at normal speed: keep the chosen one.
    if (_rate != 1) {
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          _controller.setPlaybackRate(_rate);
        }
      });
    }
  }

  String _format(double? value) =>
      value == null ? '—' : '${value.toStringAsFixed(2)}×';

  @override
  Widget build(BuildContext context) {
    final secondary = TextStyle(color: DemoTheme.textSecondary, fontSize: 13);
    return Scaffold(
      appBar: AppBar(title: const Text('Speed & controls')),
      body: ListView(
        children: [
          KeyedSubtree(
            key: ValueKey(_generation),
            child: KinescopePlayer(controller: _controller),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Playback speed', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final rate in _rates)
                      ChoiceChip(
                        label: Text('$rate×'),
                        selected: _rate == rate,
                        onSelected: (_) => _setRate(rate),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Player reports: ${_format(_reportedRate)}', style: secondary),
                Text(
                  'Measured (video seconds per real second): ${_format(_measuredRate)}',
                  style: secondary,
                ),
                const SizedBox(height: 24),
                Text(
                  'Controls hide after',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (var i = 0; i < _hideOptions.length; i++)
                      ChoiceChip(
                        label: Text(_hideOptions[i].label),
                        selected: _hideIndex == i,
                        onSelected: (_) => _setHide(i),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap the video while it plays and count until the pause button '
                  'and the seek bar go away. On pause they stay. A new value '
                  'recreates the player from the same position.',
                  style: secondary,
                ),
                const SizedBox(height: 16),
                Text(
                  'iOS only: on Android these settings do nothing.',
                  style: secondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
