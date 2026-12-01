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
import 'package:flutter_kinescope_sdk_example/kinescope_demo_config.dart';
import 'package:flutter_kinescope_sdk_example/theme/demo_theme.dart';

/// Widgets of the kotlin-kinescope-player demo main screen (0.1.23):
/// header, API token card, sections, menu rows.

/// `view_demo_app_header`: Kinescope logo + app name on white.
class DemoAppHeader extends StatelessWidget {
  final String title;

  const DemoAppHeader({super.key, this.title = 'Kinescope SDK Demo'});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: DemoTheme.demoWhite,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          const KinescopeLogo(),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: DemoTheme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// `ic_kinescope_logo_icon` (25 × 23 dp).
class KinescopeLogo extends StatelessWidget {
  final Color color;

  const KinescopeLogo({super.key, this.color = DemoTheme.textPrimary});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(25, 23),
      painter: _KinescopeLogoPainter(color),
    );
  }
}

class _KinescopeLogoPainter extends CustomPainter {
  static const _viewportWidth = 24.5228;
  static const _viewportHeight = 23.0996;
  static const _pathData =
      'M5.51758,11.9004C8.56451,11.9006 11.0342,14.4073 11.0342,17.5C11.0342,20.5927 8.56451,23.0994 5.51758,23.0996'
      'C2.47049,23.0996 0,20.5928 0,17.5C0,14.4072 2.47049,11.9004 5.51758,11.9004Z'
      'M16.9463,12.25C17.3466,12.2501 17.7208,12.4517 17.9453,12.7881L24.4629,22.5537'
      'C24.618,22.7861 24.4542,23.0994 24.1777,23.0996L17.8818,23.0996C17.4817,23.0996 17.1074,22.8986 16.8828,22.5625'
      'L10.3643,12.7959C10.2096,12.5635 10.374,12.25 10.6504,12.25L16.9463,12.25Z'
      'M5.51758,0C8.56438,0.0002 11.034,2.5071 11.0342,5.5996C11.0342,8.6923 8.56451,11.2 5.51758,11.2002'
      'C2.47049,11.2002 0,8.6924 0,5.5996C0.0002,2.507 2.47062,0 5.51758,0Z'
      'M17.2412,0C20.2882,0 22.7586,2.507 22.7588,5.5996C22.7588,8.6924 20.2883,11.2002 17.2412,11.2002'
      'C14.1942,11.2001 11.7246,8.6924 11.7246,5.5996C11.7248,2.507 14.1943,0 17.2412,0Z';

  final Color color;

  _KinescopeLogoPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _viewportWidth, size.height / _viewportHeight);
    canvas.drawPath(_parse(_pathData), Paint()..color = color);
  }

  /// Minimal parser for the absolute `M`, `L`, `C`, `Z` commands used above.
  static Path _parse(String data) {
    final path = Path();
    final tokens = RegExp(r'[MLCZ]|-?\d*\.?\d+')
        .allMatches(data)
        .map((m) => m.group(0)!)
        .toList();
    var i = 0;
    var command = 'M';
    double next() => double.parse(tokens[i++]);
    while (i < tokens.length) {
      final token = tokens[i];
      if (RegExp('[MLCZ]').hasMatch(token)) {
        command = token;
        i++;
        if (command == 'Z') {
          path.close();
          continue;
        }
      }
      switch (command) {
        case 'M':
          path.moveTo(next(), next());
          command = 'L';
        case 'L':
          path.lineTo(next(), next());
        case 'C':
          path.cubicTo(next(), next(), next(), next(), next(), next());
      }
    }
    return path;
  }

  @override
  bool shouldRepaint(_KinescopeLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// `item_main_menu_section`: small caps header above a group of rows.
class DemoMenuSectionHeader extends StatelessWidget {
  final String title;

  const DemoMenuSectionHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 0, 2),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: DemoTheme.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.72,
        ),
      ),
    );
  }
}

/// `bg_main_menu_card`: light grey rounded card with a ripple.
class DemoMenuCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  const DemoMenuCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: Material(
        color: DemoTheme.cardBackground,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: DemoTheme.cardPressed,
          highlightColor: DemoTheme.cardPressed,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// `item_main_menu`: title, optional API badge, subtitle and chevron.
class DemoMenuRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool needsApiKey;
  final VoidCallback? onTap;

  const DemoMenuRow({
    super.key,
    required this.title,
    required this.subtitle,
    this.needsApiKey = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: DemoMenuCard(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: DemoTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (needsApiKey) ...[
                          const SizedBox(width: 8),
                          const _ApiBadge(),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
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
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: DemoTheme.chevron,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ApiBadge extends StatelessWidget {
  const _ApiBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: DemoTheme.badgeBackground,
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        'API',
        style: TextStyle(color: DemoTheme.kinescopePrimary, fontSize: 11),
      ),
    );
  }
}

/// API token status card at the top of the menu.
class DemoApiKeyCard extends StatelessWidget {
  final VoidCallback onPressed;

  const DemoApiKeyCard({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final hasKey = KinescopeDemoConfig.hasApiKey;
    final key = KinescopeDemoConfig.apiKey;
    final tail = key.length > 4 ? key.substring(key.length - 4) : key;
    return DemoMenuCard(
      margin: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasKey ? 'API token: ••••$tail' : 'API token: not set',
                  style: const TextStyle(
                    color: DemoTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hasKey
                      ? 'Stored on this device only'
                      : 'Required for screens marked API',
                  style: const TextStyle(
                    color: DemoTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            style: DemoTheme.compactAccentButtonStyle(),
            onPressed: onPressed,
            child: Text(hasKey ? 'Change' : 'Enter'),
          ),
        ],
      ),
    );
  }
}

/// Asks for the Kinescope API token. Returns `true` when a token is saved.
Future<bool> showApiKeyDialog(BuildContext context) async {
  final value = await showDialog<String>(
    context: context,
    builder: (_) => const _ApiKeyDialog(),
  );
  if (value == null) {
    return false;
  }
  await KinescopeDemoConfig.saveApiKey(value);
  if (!KinescopeDemoConfig.hasApiKey && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('API token is not set')),
    );
  }
  return KinescopeDemoConfig.hasApiKey;
}

/// Owns its [TextEditingController]: it is disposed together with the text
/// field, after the dialog close animation (disposing it right after `pop`
/// fails with `_dependents.isEmpty`).
class _ApiKeyDialog extends StatefulWidget {
  const _ApiKeyDialog();

  @override
  State<_ApiKeyDialog> createState() => _ApiKeyDialogState();
}

class _ApiKeyDialogState extends State<_ApiKeyDialog> {
  late final _controller =
      TextEditingController(text: KinescopeDemoConfig.apiKey);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Kinescope API token'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Required for Playlist, the catalog in Saved videos and offline '
            'DRM licenses. It is stored on this device only.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(hintText: 'API token'),
            onSubmitted: (_) => _save(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
