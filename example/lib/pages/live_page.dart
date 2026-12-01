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
import 'package:flutter_kinescope_sdk_example/pages/demo_video_page.dart';
import 'package:flutter_kinescope_sdk_example/theme/demo_theme.dart';

/// Live stream by ID — same as `LiveActivity` in the native demo.
/// An empty ID plays [KinescopeDemoConfig.defaultLiveId]. The native player
/// shows the live badge, the start-time informer and the awaiting cover.
class LivePage extends StatefulWidget {
  const LivePage({Key? key}) : super(key: key);

  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> {
  final _input = TextEditingController();
  late KinescopePlayerController _controller;
  StreamSubscription<KinescopePlayerError>? _errors;
  String? _error;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _controller = _createController(KinescopeDemoConfig.defaultLiveId);
  }

  KinescopePlayerController _createController(String liveId) {
    final controller = KinescopePlayerController(
      liveId,
      // keepScreenOn (iOS): the screen stays on, also before the broadcast starts.
      parameters: const PlayerParameters(autoplay: true, keepScreenOn: true),
    );
    _errors?.cancel();
    _errors = controller.errors.listen((error) {
      if (mounted) {
        setState(() => _error = describePlayerError(error));
      }
    });
    return controller;
  }

  void _watch() {
    final id = _input.text.trim();
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _generation++;
      _controller = _createController(
        id.isEmpty ? KinescopeDemoConfig.defaultLiveId : id,
      );
    });
  }

  @override
  void dispose() {
    _errors?.cancel();
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live')),
      body: ListView(
        children: [
          // A new key recreates the native player for a new live ID.
          KinescopePlayer(
            key: ValueKey(_generation),
            controller: _controller,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _input,
              decoration: const InputDecoration(
                labelText: 'Live ID',
                hintText: KinescopeDemoConfig.defaultLiveId,
              ),
              onSubmitted: (_) => _watch(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton(
              style: DemoTheme.accentButtonStyle(),
              onPressed: _watch,
              child: const Text('Watch live'),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
