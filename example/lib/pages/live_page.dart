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
import 'package:flutter_kinescope_sdk_example/theme/demo_theme.dart';

/// Live stream by id, the same screen as Live in the native demo apps.
/// Shows a stub until an id is entered. Protected live (DRM) needs a physical device.
class LivePage extends StatefulWidget {
  const LivePage({Key? key}) : super(key: key);

  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> {
  final _idController = TextEditingController();
  KinescopePlayerController? _controller;

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  void _play() {
    final id = _idController.text.trim();
    if (id.isEmpty) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      // A new player per id: the previous one is disposed with its widget.
      _controller = KinescopePlayerController(
        id,
        parameters: const PlayerParameters(
          autoplay: true,
          nowPlaying: true,
          keepScreenOn: true,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      appBar: AppBar(title: const Text('Live')),
      body: ListView(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: controller == null
                ? const _LiveStub()
                : KinescopePlayer(
                    key: ValueKey(controller.videoId),
                    controller: controller,
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _idController,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: 'Live video ID or link',
                    ),
                    onSubmitted: (_) => _play(),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: DemoTheme.kinescopePrimary,
                  ),
                  onPressed: _play,
                  child: const Text('PLAY'),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Live indicator, quality choice and Audio are in the native '
              'player chrome. A DRM-protected stream plays on a physical '
              'device only. The Lock Screen shows the stream as live. '
              'The screen stays on, also before the broadcast starts.',
              style: TextStyle(fontSize: 13, color: DemoTheme.secondaryText),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveStub extends StatelessWidget {
  const _LiveStub();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: DemoTheme.demoBlack,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sensors, color: Colors.white54, size: 40),
            SizedBox(height: 8),
            Text(
              'Enter a live video ID',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
