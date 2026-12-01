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
import 'package:flutter_kinescope_sdk_example/pages/live_page.dart';
import 'package:flutter_kinescope_sdk_example/pages/offline_download_page.dart';
import 'package:flutter_kinescope_sdk_example/pages/player_options_page.dart';
import 'package:flutter_kinescope_sdk_example/pages/player_page.dart';
import 'package:flutter_kinescope_sdk_example/pages/playlist_page.dart';
import 'package:flutter_kinescope_sdk_example/theme/demo_theme.dart';

/// Stand home screen: API token card, demo screens in sections, versions at the bottom.
/// Same layout as the home screen of the native iOS and Android demo apps.
class MenuPage extends StatefulWidget {
  const MenuPage({Key? key}) : super(key: key);

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _DemoItem {
  final String title;
  final String details;
  final bool needsApiKey;
  final bool enabled;
  final VoidCallback onTap;

  const _DemoItem({
    required this.title,
    required this.details,
    required this.onTap,
    this.needsApiKey = false,
    this.enabled = true,
  });
}

class _MenuPageState extends State<MenuPage> {
  bool get _nativeSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  bool get _isIos => !kIsWeb && Platform.isIOS;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      KinescopeOfflineDownload.instance.initialize(
        apiKey: KinescopeDemoConfig.apiKey,
      );
      // Media services, player images and chrome get ready while the menu is idle.
      KinescopeWarmup.start();
    });
  }

  @override
  Widget build(BuildContext context) {
    final sections = <String, List<_DemoItem>>{
      'Playback': [
        _DemoItem(
          title: 'Playlist',
          details: _nativeSupported
              ? 'Videos from your account with a playlist panel'
              : 'Android and iOS only',
          needsApiKey: true,
          enabled: _nativeSupported,
          onTap: () => _push(const PlaylistPage()),
        ),
        _DemoItem(
          title: 'Player',
          details: 'Sample video, controller buttons, status and time updates',
          onTap: () => _openPlayer(DemoSamples.player, 'Player'),
        ),
        _DemoItem(
          title: 'Live',
          details: 'Live stream by ID, including DRM-protected',
          onTap: () => _push(const LivePage()),
        ),
      ],
      'Player features': [
        _DemoItem(
          title: 'Subtitles',
          details: 'Subtitle tracks and styling',
          onTap: () => _openPlayer(DemoSamples.subtitles, 'Subtitles'),
        ),
        _DemoItem(
          title: 'Chapters',
          details: 'Chapter markers on the timeline',
          onTap: () => _openPlayer(DemoSamples.chapters, 'Chapters'),
        ),
        _DemoItem(
          title: 'Player options',
          details: 'Controls, hidden elements, accent color, fullscreen from code',
          onTap: () => _push(const PlayerOptionsPage()),
        ),
      ],
      'Protected content': [
        _DemoItem(
          title: 'DRM',
          details: _isIos
              ? 'FairPlay-protected video, physical device only'
              : 'DRM-protected video',
          onTap: () => _openPlayer(DemoSamples.drm, 'DRM'),
        ),
        _DemoItem(
          title: 'Saved videos',
          details: _nativeSupported
              ? 'Download videos, DRM included, and play them offline'
              : 'Android and iOS only',
          needsApiKey: true,
          enabled: _nativeSupported,
          onTap: () => _push(const OfflineDownloadPage()),
        ),
      ],
    };

    return Scaffold(
      backgroundColor: DemoTheme.groupedBackground,
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _BrandMark(),
            SizedBox(width: 8),
            Text('Kinescope SDK Demo'),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          children: [
            _TokenCard(onEdit: _editApiKey),
            const SizedBox(height: 24),
            for (final entry in sections.entries) ...[
              _SectionTitle(entry.key),
              for (final item in entry.value) ...[
                _DemoRow(item: item),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 16),
            ],
            Text(
              _isIos
                  ? 'flutter_kinescope_sdk ${KinescopeDemoConfig.pluginVersion}'
                      ' · KinescopeSDK ${KinescopeDemoConfig.iosSdkVersion}'
                  : 'flutter_kinescope_sdk ${KinescopeDemoConfig.pluginVersion}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: DemoTheme.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _openPlayer(String videoId, String title) {
    _push(PlayerPage(videoId: videoId, title: title));
  }

  /// The key is kept on this device only (`shared_preferences`), never sent anywhere else.
  Future<void> _editApiKey() async {
    // The dialog owns its text controller: disposing it here, while the dialog
    // is still animating out, broke the framework (`_dependents.isEmpty`).
    final result = await showDialog<_KeyResult>(
      context: context,
      builder: (_) => _ApiKeyDialog(
        initial: KinescopeDemoConfig.isKeyFromDevice ? KinescopeDemoConfig.apiKey : null,
      ),
    );
    if (result == null) {
      return;
    }
    await KinescopeDemoConfig.save(result.key);
    final key = KinescopeDemoConfig.apiKey;
    if (key == null) {
      await KinescopeOfflineDownload.instance.clearApiKey();
    } else {
      await KinescopeOfflineDownload.instance.initialize(apiKey: key);
    }
    if (mounted) {
      setState(() {});
    }
  }
}

/// `key == null` clears the key typed on the device.
class _KeyResult {
  final String? key;

  const _KeyResult(this.key);
}

class _ApiKeyDialog extends StatefulWidget {
  final String? initial;

  const _ApiKeyDialog({this.initial});

  @override
  State<_ApiKeyDialog> createState() => _ApiKeyDialogState();
}

class _ApiKeyDialogState extends State<_ApiKeyDialog> {
  late final _controller = TextEditingController(text: widget.initial ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('API key'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Paste an API key from your Kinescope account. '
            'It is kept on this device only.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(hintText: 'API key'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(const _KeyResult(null)),
          child: const Text('Clear'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_KeyResult(_controller.text)),
          child: const Text('Save'),
        ),
      ],
    );
  }
}



class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: DemoTheme.kinescopePrimary,
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Icon(Icons.play_arrow_rounded, size: 18, color: Colors.white),
    );
  }
}

class _TokenCard extends StatelessWidget {
  final VoidCallback onEdit;

  const _TokenCard({required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final key = KinescopeDemoConfig.apiKey;
    final String title;
    final String details;
    if (key == null) {
      title = 'API token: not set';
      details = 'Required for screens marked API';
    } else {
      final suffix = key.length > 4 ? key.substring(key.length - 4) : key;
      title = 'API token: …$suffix';
      details = KinescopeDemoConfig.isKeyFromDevice
          ? 'Entered on this device. Used by screens marked API'
          : 'Build default. Used by screens marked API';
    }

    return _Card(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: DemoTheme.playlistTextPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  details,
                  style: const TextStyle(
                    fontSize: 13,
                    color: DemoTheme.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: DemoTheme.kinescopePrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            onPressed: onEdit,
            child: Text(KinescopeDemoConfig.hasApiKey ? 'CHANGE' : 'ENTER'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.4,
          color: DemoTheme.secondaryText,
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      decoration: BoxDecoration(
        color: DemoTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}

class _DemoRow extends StatelessWidget {
  final _DemoItem item;

  const _DemoRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final locked = item.needsApiKey && !KinescopeDemoConfig.hasApiKey;
    return Opacity(
      opacity: item.enabled ? 1 : 0.5,
      child: Material(
        color: DemoTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          highlightColor: DemoTheme.cardPressed,
          onTap: !item.enabled
              ? null
              : locked
                  ? () => _askForApiKey(context)
                  : item.onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: DemoTheme.playlistTextPrimary,
                            ),
                          ),
                          if (item.needsApiKey) ...[
                            const SizedBox(width: 6),
                            const _ApiBadge(),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.details,
                        style: const TextStyle(
                          fontSize: 13,
                          color: DemoTheme.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: DemoTheme.tertiaryText,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _askForApiKey(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('API key needed'),
        content: const Text(
          'This screen loads videos from your account. '
          'Add a Kinescope API key first: ENTER on the token card.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _ApiBadge extends StatelessWidget {
  const _ApiBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: DemoTheme.kinescopePrimary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        'API',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: DemoTheme.kinescopePrimary,
        ),
      ),
    );
  }
}
