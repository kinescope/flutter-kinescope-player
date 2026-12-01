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

/// Colors and styles of the kotlin-kinescope-player demo app (0.1.23).
abstract class DemoTheme {
  static const kinescopePrimary = Color(0xFF6161FC);
  static const demoBlack = Color(0xFF111111);
  static const demoWhite = Color(0xFFFFFFFF);

  /// `playlist_text_primary`
  static const textPrimary = Color(0xFF111111);

  /// `playlist_text_secondary`
  static const textSecondary = Color(0xA3111111);

  /// `playlist_background` — menu cards.
  static const cardBackground = Color(0xFFF5F5F5);

  /// `playlist_item_active` — card ripple.
  static const cardPressed = Color(0x0A111111);

  /// `bg_main_menu_badge`
  static const badgeBackground = Color(0x1A6161FC);

  /// `ic_main_menu_chevron`
  static const chevron = Color(0x52111111);

  /// Kept for the existing offline screens.
  static const playlistTextPrimary = textPrimary;
  static const emptyText = textSecondary;

  static ThemeData materialTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: kinescopePrimary,
        primary: kinescopePrimary,
        surface: demoWhite,
      ),
      scaffoldBackgroundColor: demoWhite,
      appBarTheme: const AppBarTheme(
        backgroundColor: demoWhite,
        foregroundColor: textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: kinescopePrimary,
        foregroundColor: demoWhite,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? demoWhite : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? kinescopePrimary : null,
        ),
      ),
    );
  }

  /// `DemoAccentButton` — full-width accent button.
  static ButtonStyle accentButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: kinescopePrimary,
      foregroundColor: demoWhite,
      minimumSize: const Size(double.infinity, 48),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      textStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  /// `DemoAccentButton` in a row (API token card): compact, wraps its text.
  static ButtonStyle compactAccentButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: kinescopePrimary,
      foregroundColor: demoWhite,
      elevation: 0,
      minimumSize: const Size(0, 32),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      textStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
