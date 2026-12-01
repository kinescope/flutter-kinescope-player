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
import 'package:flutter_kinescope_sdk_example/theme/demo_theme.dart';

/// Human-readable text for [KinescopePlayerError], shared by the demo screens.
String describePlayerError(KinescopePlayerError error) {
  if (error.code == KinescopePlayerError.drmNotSupported) {
    return 'This device cannot play protected video: Android 7.1 or newer is needed.';
  }
  return error.message ?? 'Failed to load video';
}

/// One video with fixed [PlayerParameters]: Subtitles, Chapters, DRM screens.
class DemoVideoPage extends StatefulWidget {
  final String title;
  final String videoId;
  final PlayerParameters parameters;

  const DemoVideoPage({
    Key? key,
    required this.title,
    required this.videoId,
    this.parameters = const PlayerParameters(),
  }) : super(key: key);

  @override
  State<DemoVideoPage> createState() => _DemoVideoPageState();
}

class _DemoVideoPageState extends State<DemoVideoPage> {
  late final KinescopePlayerController _controller;
  StreamSubscription<KinescopePlayerError>? _errors;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = KinescopePlayerController(
      widget.videoId,
      parameters: widget.parameters,
    );
    _errors = _controller.errors.listen((error) {
      if (mounted) {
        setState(() => _error = describePlayerError(error));
      }
    });
  }

  @override
  void dispose() {
    _errors?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        children: [
          KinescopePlayer(controller: _controller),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _error ?? 'Video ID: ${widget.videoId}',
              style: TextStyle(
                color: _error != null
                    ? Theme.of(context).colorScheme.error
                    : DemoTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
