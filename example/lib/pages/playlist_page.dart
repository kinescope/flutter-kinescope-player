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
import 'package:flutter_kinescope_sdk_example/widgets/demo_widgets.dart';

/// Videos of the account behind the API token — same as `PlaylistActivity`
/// in the native demo: the first video starts automatically, tap a row to play
/// another one. Reloads as soon as the token is entered or changed.
class PlaylistPage extends StatefulWidget {
  const PlaylistPage({Key? key}) : super(key: key);

  @override
  State<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends State<PlaylistPage> {
  final _downloads = KinescopeOfflineDownload.instance;

  List<KinescopeCatalogVideo> _videos = const [];
  bool _loading = false;
  String? _error;

  KinescopeCatalogVideo? _current;
  KinescopePlayerController? _controller;
  StreamSubscription<KinescopePlayerError>? _playerErrors;
  String? _playerError;

  /// Ignores results of a load started with an older token.
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    KinescopeDemoConfig.apiKeyNotifier.addListener(_reload);
    // setState is not allowed inside initState.
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  @override
  void dispose() {
    KinescopeDemoConfig.apiKeyNotifier.removeListener(_reload);
    _playerErrors?.cancel();
    super.dispose();
  }

  Future<void> _reload() async {
    if (!mounted) {
      return;
    }
    final generation = ++_loadGeneration;
    if (!KinescopeDemoConfig.hasApiKey) {
      setState(() {
        _videos = const [];
        _error = null;
        _loading = false;
        _select(null);
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final videos = await _downloads.getVideoCatalog();
      if (!mounted || generation != _loadGeneration) {
        return;
      }
      setState(() {
        _videos = videos;
        _loading = false;
        // A new token means another account: start its first video.
        final keep = videos.any((video) => video.id == _current?.id);
        if (!keep) {
          _select(videos.isEmpty ? null : videos.first);
        }
      });
    } on Object catch (error) {
      if (!mounted || generation != _loadGeneration) {
        return;
      }
      setState(() {
        _videos = const [];
        _loading = false;
        _error = 'Failed to load videos. Check the API token.\n$error';
        _select(null);
      });
    }
  }

  /// Call inside `setState`.
  ///
  /// One player for the whole list: another video goes through
  /// `controller.load`, like `loadVideo` in the native demo. A new
  /// `KinescopePlayer` per video would create a new native player and view
  /// each time and wait for them before the video could start.
  void _select(KinescopeCatalogVideo? video) {
    _playerError = null;
    _current = video;
    if (video == null) {
      _playerErrors?.cancel();
      _playerErrors = null;
      _controller = null;
      return;
    }
    final existing = _controller;
    if (existing != null) {
      existing.load(video.id);
      return;
    }
    final controller = KinescopePlayerController(
      video.id,
      // No poster between videos: black until the first frame.
      parameters: const PlayerParameters(autoplay: true, showPoster: false),
    );
    _playerErrors = controller.errors.listen((error) {
      if (mounted) {
        setState(() => _playerError = describePlayerError(error));
      }
    });
    _controller = controller;
  }

  Future<void> _editApiKey() async {
    // The list reloads through apiKeyNotifier.
    await showApiKeyDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final current = _current;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Playlist'),
        actions: [
          IconButton(
            tooltip: 'API token',
            icon: const Icon(Icons.key_outlined),
            onPressed: _editApiKey,
          ),
        ],
      ),
      body: Column(
        children: [
          if (controller != null && current != null)
            // Same player for every video: rows switch it with load().
            KinescopePlayer(controller: controller)
          else
            const AspectRatio(
              aspectRatio: 16 / 9,
              child: ColoredBox(color: DemoTheme.demoBlack),
            ),
          if (_playerError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                _playerError!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 13,
                ),
              ),
            ),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (!KinescopeDemoConfig.hasApiKey) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Notice(
            text: 'Enter the API token to see the videos of your account.',
            action: 'Enter API token',
            onPressed: _editApiKey,
          ),
        ],
      );
    }
    if (_loading && _videos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Notice(text: _error!, action: 'Retry', onPressed: _reload),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _editApiKey,
            child: const Text('Change API token'),
          ),
        ],
      );
    }
    return RefreshIndicator(
      onRefresh: _reload,
      child: _videos.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(24),
              children: const [
                Text(
                  'No videos in this account.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: DemoTheme.textSecondary),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _videos.length,
              itemBuilder: (context, index) {
                final video = _videos[index];
                return _PlaylistRow(
                  video: video,
                  active: video.id == _current?.id,
                  onTap: () => setState(() => _select(video)),
                );
              },
            ),
    );
  }
}

class _PlaylistRow extends StatelessWidget {
  final KinescopeCatalogVideo video;
  final bool active;
  final VoidCallback onTap;

  const _PlaylistRow({
    required this.video,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final duration = video.durationLabel;
    final subtitle = video.subtitle;
    return Material(
      color: active ? DemoTheme.cardPressed : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  width: 112,
                  height: 63,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _Thumbnail(url: video.posterUrl),
                      if (duration.isNotEmpty)
                        Positioned(
                          right: 4,
                          bottom: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: DemoTheme.textSecondary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              duration,
                              style: const TextStyle(
                                color: DemoTheme.demoWhite,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: DemoTheme.textPrimary,
                        fontSize: 15,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null && subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: DemoTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  final String? url;

  const _Thumbnail({required this.url});

  static const _placeholder = ColoredBox(color: Color(0xFFE8E8E8));

  @override
  Widget build(BuildContext context) {
    final src = url;
    if (src == null || src.isEmpty) {
      return _placeholder;
    }
    return Image.network(
      src,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _placeholder,
    );
  }
}

class _Notice extends StatelessWidget {
  final String text;
  final String action;
  final VoidCallback onPressed;

  const _Notice({
    required this.text,
    required this.action,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return DemoMenuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: const TextStyle(color: DemoTheme.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: DemoTheme.compactAccentButtonStyle(),
            onPressed: onPressed,
            child: Text(action),
          ),
        ],
      ),
    );
  }
}
