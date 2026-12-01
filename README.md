# Flutter Kinescope SDK

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://kinescope.io/)

Flutter plugin for the [Kinescope](https://kinescope.io/) video player.

One Dart API (`KinescopePlayer` + `KinescopePlayerController`) on every platform.  
Under the hood there are **three implementations**:

| Part | Platforms | Engine |
| ---- | --------- | ------ |
| **Native** | Android | [`kotlin-kinescope-player` 0.1.23](https://github.com/kinescope/kotlin-kinescope-player) · ExoPlayer · native UI (fullscreen, PiP, settings, offline, DRM) |
| **Native** | iOS | [`ios-kinescope-player` 1.0.5](https://github.com/kinescope/ios-kinescope-player) · AVPlayer · native UI (fullscreen, PiP, settings, offline, DRM) |
| **Embed** | Web | Kinescope iframe / JS API |

## Key features

- **Native players** — Android (ExoPlayer) and iOS (AVPlayer) with the native Kinescope UI: fullscreen (button, from code, on rotation), Picture-in-Picture, settings, subtitles, chapters. Web uses the embed.
- **DRM** — Widevine on Android, FairPlay on iOS, for VOD and protected live, with no extra DRM setup. Protected live on Android needs 7.1+. Authorization Backend token and domain restrictions (`referer`) are supported.
- **Offline downloads** — download a video at a chosen quality and play it without a network, DRM-protected videos included:
  - **Quality picker** — one rendition is saved, and the player settings show that quality on playback. Without a height the highest quality is downloaded.
  - **Any source** — a Kinescope video id, a `kinescope.io` page / embed URL, or a direct HLS manifest (`.m3u8`; DASH `.mpd` on Android).
  - **DRM offline** — Widevine offline license on Android, persistent FairPlay key on iOS.
  - **Progress and library** — progress and state stream, list of downloads, remove.
  - **Account catalog** — the videos of the API token's account (title, duration, poster). A video without DRM downloads by id or link with no token; on Android the token is also used for DRM licenses.
  - **Background** — Android downloads in a foreground service with a notification; iOS uses a background download session that resumes after the app restarts.
  - **Offline player** — `KinescopeOfflinePlayer` plays the file with the same native UI as online.
- **Live** — live badge and the scheduled start time before the broadcast (with a countdown on Android).
- **Customization** — accent color, per-element visibility of the controls, watermark, `preload`.
- **Control from Dart** — play, pause, seek, volume, fullscreen, status / time streams and an error stream on `KinescopePlayerController`.

## Installation

```yaml
dependencies:
  flutter_kinescope_sdk: ^0.2.7
```

| | |
| --- | --- |
| Flutter | `>= 3.35.0` |
| Dart | `>= 3.9.0 < 4.0.0` |
| Android | `minSdk 24`, **JDK 17** · protected live (Widevine over HLS) needs Android 7.1+ |
| iOS | Swift, **iOS 15**, Xcode · Swift Package Manager **or** CocoaPods (one extra Podfile line, see below) |

**Android** — manifest (PiP, `configChanges`), JDK 17 and the API token for offline / DRM → [Android setup](doc/android-native.md#setup).

**iOS** — deployment target, SPM / CocoaPods, PiP and background audio → [iOS setup](doc/ios-native.md#setup).

> **iOS with CocoaPods:** `KinescopeSDK` is not on CocoaPods Trunk, so add this line to the `Runner` target in `ios/Podfile`, otherwise `pod install` fails:
>
> ```ruby
> pod 'KinescopeSDK', :git => 'https://github.com/kinescope/ios-kinescope-player.git', :tag => '1.0.5'
> ```
>
> With Swift Package Manager nothing extra is needed. Details → [doc/ios-native.md](doc/ios-native.md#setup).

### Quick start

```dart
KinescopePlayer(
  controller: KinescopePlayerController(
    'yourVideoId',
    parameters: const PlayerParameters(
      autoplay: true,
      muted: true,
    ),
  ),
  aspectRatio: 16 / 9,
)
```

Same widget everywhere: native player on Android and iOS, embed on Web.

Offline:

```dart
final downloads = KinescopeOfflineDownload.instance;
await downloads.initialize(apiKey: 'your-kinescope-api-token'); // catalog and DRM

final qualities = await downloads.listDownloadQualities('yourVideoId');
final info = await downloads.downloadVideo(
  'yourVideoId',
  videoHeightPx: qualities.first.height,
  qualityHint: qualities.first.label,
);

KinescopeOfflinePlayer(contentId: info.contentId);
```

## Documentation

### Getting started

| Topic | Android | iOS | Web |
| ----- | ------- | --- | --- |
| Platform overview | [Android features](doc/android-native.md#android-features) | [iOS player](doc/ios-native.md#ios-player) | [Web embed](doc/embed-webview.md) |
| Setup | [Setup](doc/android-native.md#setup) | [Setup](doc/ios-native.md#setup) | — |
| API token | [API key](doc/android-native.md#1-api-key-offline--drm) | [API key](doc/ios-native.md#api-key) | — |
| Online playback | [Online playback](doc/android-native.md#online-playback) | [Online playback](doc/ios-native.md#online-playback) | [Playback](doc/embed-webview.md#playback) |
| Example app | [Example app](doc/android-native.md#example-app) | same app | — |

### Shared API

| Topic | Doc |
| ----- | --- |
| `KinescopePlayer` widget | [api.md — KinescopePlayer](doc/api.md#kinescopeplayer) |
| `KinescopePlayerController` methods | [api.md — Available methods](doc/api.md#available-methods) |
| All `PlayerParameters` by platform | [api.md — All parameters](doc/api.md#all-parameters) |
| Platform notes | [api.md — Platform notes](doc/api.md#platform-notes) |

### Player

| Topic | Android | iOS | Web |
| ----- | ------- | --- | --- |
| Parameters applied natively | [PlayerParameters on Android](doc/android-native.md#playerparameters-on-android) | [Online playback](doc/ios-native.md#online-playback) | [Embed parameters](doc/embed-webview.md#useful-embed-parameters) |
| Fullscreen (from code, on rotation) | [Fullscreen](doc/android-native.md#fullscreen) | [Fullscreen from code](doc/ios-native.md#fullscreen-from-code) | — |
| UI customization, hiding controls | [UI customization](doc/android-native.md#ui-customization) | [Hiding controls and own images](doc/ios-native.md#hiding-controls-and-own-images) | — |
| Watermark | [Watermark](doc/android-native.md#watermark) | [Watermark](doc/ios-native.md#watermark) | [Embed parameters](doc/embed-webview.md#useful-embed-parameters) |
| Preload | [Preload](doc/android-native.md#preload) | [Online playback](doc/ios-native.md#online-playback) | — |
| Background playback, Lock Screen, screen lock | — | [Background playback](doc/ios-native.md#background-playback-and-lock-screen) · [Screen lock](doc/ios-native.md#screen-lock) | — |
| Errors and versions | [Errors](doc/android-native.md#errors) · [Versions](doc/android-native.md#versions) | — | — |
| Events and controller | — | — | [Events & controller](doc/embed-webview.md#events--controller) |
| Native UI | [Native UI](doc/android-native.md#native-ui-0123) | [Native UI](doc/ios-native.md#native-ui-105) | — |

### Live and DRM

| Topic | Android | iOS |
| ----- | ------- | --- |
| Live and protected live | [Live](doc/android-native.md#live) | [Live and protected live](doc/ios-native.md#live-and-protected-live) |
| DRM Authorization Backend | [DRM Authorization Backend](doc/android-native.md#drm-authorization-backend) | [DRM Authorization Backend](doc/ios-native.md#drm-authorization-backend) |
| Domain restrictions | [Domain restrictions](doc/android-native.md#domain-restrictions) | [Domain restrictions](doc/ios-native.md#domain-restrictions) |

### Offline

| Topic | Android | iOS |
| ----- | ------- | --- |
| Download and offline playback | [Offline download & playback](doc/android-native.md#offline-download--playback) | [iOS player](doc/ios-native.md#ios-player) |
| API token for the catalog and DRM | [API key](doc/android-native.md#1-api-key-offline--drm) | [API key](doc/ios-native.md#api-key) |

### Example app

```bash
cd example
flutter run
```

The home screen is the stand layout of the native demo apps: an **API token** card on top, demo screens in sections, versions of the plugin and the native player at the bottom.

| Section | Screens |
| --- | --- |
| Playback | Playlist (API), Player (playback from Flutter: play, seek, volume, fullscreen), Live (stream by id, including DRM) |
| Player features | Subtitles, Chapters, Custom Player (`PlayerParameters`: colors, controls, watermark, preload) |
| Protected content | DRM (Widevine on Android, FairPlay on an iOS device), Saved videos (offline downloads, including DRM; download by link works without a token, the account catalog needs one) |

The API key is entered on the device (token card) and kept there; a blank value clears it, also in the plugin.

### Releases

[Changelog](CHANGELOG.md) — release history.

## License

[Apache License, Version 2.0](https://www.apache.org/licenses/LICENSE-2.0)
