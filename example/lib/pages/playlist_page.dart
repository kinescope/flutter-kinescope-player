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
import 'package:flutter/services.dart';
import 'package:flutter_kinescope_sdk/flutter_kinescope_sdk.dart';
import 'package:flutter_kinescope_sdk_example/theme/demo_theme.dart';

/// Playlist: player on top, videos of the account below, the same screen as
/// Playlist in the native demo apps. Needs an API key. The first video starts
/// when the screen opens.
class PlaylistPage extends StatefulWidget {
  const PlaylistPage({Key? key}) : super(key: key);

  @override
  State<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends State<PlaylistPage> {
  List<KinescopeCatalogVideo> _videos = const [];
  KinescopePlayerController? _controller;
  String? _selectedId;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final videos = (await KinescopeOfflineDownload.instance.getVideoCatalog())
          .where((video) => video.id.isNotEmpty)
          .toList();
      if (!mounted) {
        return;
      }
      setState(() {
        _videos = videos;
        _loading = false;
        if (videos.isNotEmpty) {
          _selectedId = videos.first.id;
          _controller = KinescopePlayerController(
            videos.first.id,
            parameters: const PlayerParameters(autoplay: true),
          );
        }
      });
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = '$error';
      });
    }
  }

  void _play(KinescopeCatalogVideo video) {
    final controller = _controller;
    if (controller == null || video.id == _selectedId) {
      return;
    }
    controller.load(video.id);
    setState(() => _selectedId = video.id);
  }

  Future<void> _copyLink(KinescopeCatalogVideo video) async {
    await Clipboard.setData(
      ClipboardData(text: 'https://kinescope.io/${video.id}'),
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Link copied'),
          duration: Duration(milliseconds: 1500),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final index = _videos.indexWhere((video) => video.id == _selectedId);
    return Scaffold(
      backgroundColor: DemoTheme.demoWhite,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: controller == null
                  ? const ColoredBox(color: DemoTheme.demoBlack)
                  : KinescopePlayer(controller: controller),
            ),
            const Divider(height: 1, color: Color(0x14111111)),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    color: DemoTheme.playlistTextPrimary,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Playlist',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: DemoTheme.playlistTextPrimary,
                        ),
                      ),
                      if (index >= 0) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${index + 1} of ${_videos.length} videos',
                          style: const TextStyle(
                            fontSize: 12,
                            color: DemoTheme.emptyText,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Expanded(child: _buildList()),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = _error;
    if (error != null) {
      return _Message('Could not load the videos of your account.\n$error');
    }
    if (_videos.isEmpty) {
      return const _Message('No videos in this account yet.');
    }
    return ListView.builder(
      itemCount: _videos.length,
      itemExtent: 80,
      itemBuilder: (context, i) {
        final video = _videos[i];
        return _PlaylistRow(
          video: video,
          index: i + 1,
          selected: video.id == _selectedId,
          onTap: () => _play(video),
          onCopy: () => _copyLink(video),
        );
      },
    );
  }
}

class _PlaylistRow extends StatelessWidget {
  final KinescopeCatalogVideo video;
  final int index;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onCopy;

  const _PlaylistRow({
    required this.video,
    required this.index,
    required this.selected,
    required this.onTap,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final poster = video.posterUrl;
    final duration = video.durationLabel;
    return Material(
      color: selected ? const Color(0x0A111111) : DemoTheme.demoWhite,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 16, 12),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                child: Center(
                  child: selected
                      ? const Icon(
                          Icons.equalizer_rounded,
                          size: 18,
                          color: DemoTheme.playlistTextPrimary,
                        )
                      : Text(
                          '$index',
                          style: const TextStyle(
                            fontSize: 14,
                            color: DemoTheme.emptyText,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  width: 100,
                  height: 56,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const ColoredBox(color: Color(0xFFE8E8E8)),
                      if (poster != null)
                        Image.network(
                          poster,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox(),
                        ),
                      if (duration.isNotEmpty)
                        Positioned(
                          right: 4,
                          bottom: 4,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xA3111111),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: Text(
                                duration,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white,
                                ),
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
                child: Text(
                  video.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: DemoTheme.playlistTextPrimary,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.link, size: 22),
                color: DemoTheme.emptyText,
                tooltip: 'Copy link',
                onPressed: onCopy,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;

  const _Message(this.text);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: DemoTheme.emptyText),
        ),
      ),
    );
  }
}
