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

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinescope_sdk/flutter_kinescope_sdk.dart';
import 'package:flutter_kinescope_sdk_example/kinescope_demo_config.dart';
import 'package:flutter_kinescope_sdk_example/pages/custom_player_page.dart';
import 'package:flutter_kinescope_sdk_example/pages/demo_video_page.dart';
import 'package:flutter_kinescope_sdk_example/pages/live_page.dart';
import 'package:flutter_kinescope_sdk_example/pages/offline_download_page.dart';
import 'package:flutter_kinescope_sdk_example/pages/player_page.dart';
import 'package:flutter_kinescope_sdk_example/pages/playlist_page.dart';
import 'package:flutter_kinescope_sdk_example/pages/speed_controls_page.dart';
import 'package:flutter_kinescope_sdk_example/theme/demo_theme.dart';
import 'package:flutter_kinescope_sdk_example/widgets/demo_widgets.dart';

/// Main menu — same layout as `MainActivity` of the kotlin-kinescope-player
/// demo app: API token card, screens grouped into sections, SDK version.
class MenuPage extends StatefulWidget {
  const MenuPage({Key? key}) : super(key: key);

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuItem {
  final String title;
  final String subtitle;
  final WidgetBuilder builder;
  final bool needsApiKey;
  final bool enabled;

  const _MenuItem(
    this.title,
    this.subtitle,
    this.builder, {
    this.needsApiKey = false,
    this.enabled = true,
  });
}

class _MenuSection {
  final String title;
  final List<_MenuItem> items;

  const _MenuSection(this.title, this.items);
}

class _MenuPageState extends State<MenuPage> {
  String? _nativeSdkVersion;

  List<_MenuSection> get _sections => [
        _MenuSection('Playback', [
          _MenuItem(
            'Playlist',
            KinescopeDemoConfig.offlineSupported
                ? 'Videos from your account with a playlist panel'
                : 'Videos from your account (Android and iOS)',
            (_) => const PlaylistPage(),
            needsApiKey: true,
            enabled: KinescopeDemoConfig.offlineSupported,
          ),
          _MenuItem(
            'Player',
            'Playback from Flutter: play, seek, volume, fullscreen',
            (_) => const PlayerPage(),
          ),
          _MenuItem(
            'Live',
            'Live stream by ID, including DRM-protected',
            (_) => const LivePage(),
          ),
        ]),
        _MenuSection('Player features', [
          _MenuItem(
            'Subtitles',
            'Subtitle tracks and styling',
            (_) => const DemoVideoPage(
              title: 'Subtitles',
              videoId: KinescopeDemoConfig.subtitlesVideoId,
              parameters: PlayerParameters(autoplay: true, texttrack: true),
            ),
          ),
          _MenuItem(
            'Chapters',
            'Chapter markers on the timeline',
            (_) => const DemoVideoPage(
              title: 'Chapters',
              videoId: KinescopeDemoConfig.chaptersVideoId,
              parameters: PlayerParameters(autoplay: true, texttrack: true),
            ),
          ),
          // iOS only: the Android player has no speed or controls-timeout API here.
          if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS)
            _MenuItem(
              'Speed & controls',
              'Playback speed from code and how long the controls stay',
              (_) => const SpeedControlsPage(),
            ),
          _MenuItem(
            'Custom Player',
            'PlayerParameters: colors, controls, watermark, preload',
            (_) => const CustomPlayerPage(),
          ),
        ]),
        _MenuSection('Protected content', [
          _MenuItem(
            'DRM',
            defaultTargetPlatform == TargetPlatform.iOS
                ? 'FairPlay-protected video, physical device only'
                : 'Widevine-protected video',
            (_) => const DemoVideoPage(
              title: 'DRM',
              videoId: KinescopeDemoConfig.drmVideoId,
              parameters: PlayerParameters(autoplay: true),
            ),
          ),
          _MenuItem(
            'Saved videos',
            KinescopeDemoConfig.offlineSupported
                ? 'Offline downloads, including DRM'
                : 'Offline downloads (Android and iOS)',
            (_) => const OfflineDownloadPage(),
            enabled: KinescopeDemoConfig.offlineSupported,
          ),
        ]),
      ];

  @override
  void initState() {
    super.initState();
    // iOS: media services, player images and chrome get ready while the menu
    // is idle, so the first player after install opens without a hitch.
    WidgetsBinding.instance.addPostFrameCallback((_) => KinescopeWarmup.start());
    KinescopeSdkInfo.nativeSdkVersion().then((version) {
      if (mounted) {
        setState(() => _nativeSdkVersion = version);
      }
    });
  }

  /// Screens that call the Kinescope API need a token; ask for it first.
  Future<void> _open(_MenuItem item) async {
    if (item.needsApiKey && !KinescopeDemoConfig.hasApiKey) {
      final saved = await showApiKeyDialog(context);
      if (mounted) {
        setState(() {});
      }
      if (!saved || !mounted) {
        return;
      }
    }
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: item.builder));
  }

  Future<void> _editApiKey() async {
    await showApiKeyDialog(context);
    if (mounted) {
      setState(() {});
    }
  }

  String get _versionLabel {
    final plugin = 'flutter_kinescope_sdk ${KinescopeSdkInfo.pluginVersion}';
    final native = _nativeSdkVersion;
    return native == null ? plugin : '$plugin · Kinescope Android SDK $native';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DemoTheme.demoWhite,
      body: SafeArea(
        child: Column(
          children: [
            const DemoAppHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  DemoApiKeyCard(onPressed: _editApiKey),
                  for (final section in _sections) ...[
                    DemoMenuSectionHeader(section.title),
                    for (final item in section.items)
                      DemoMenuRow(
                        title: item.title,
                        subtitle: item.subtitle,
                        needsApiKey: item.needsApiKey,
                        onTap: item.enabled ? () => _open(item) : null,
                      ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Text(
                _versionLabel,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: DemoTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
