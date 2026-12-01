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
- **Offline downloads** — download a video at a chosen quality and play it without a network, DRM-protected videos included. See [Offline downloads](#offline-downloads).
- **Live** — live badge and the scheduled start time before the broadcast (with a countdown on Android).
- **Customization** — accent color, per-element visibility of the controls, watermark, `preload`.
- **Control from Dart** — play, pause, seek, volume, fullscreen, status / time streams and an error stream on `KinescopePlayerController`.

### Offline downloads

`KinescopeOfflineDownload` + `KinescopeOfflinePlayer`, the same Dart API on Android and iOS:

- **Quality picker** — `listDownloadQualities` returns the available heights; one rendition is saved, and the player settings show that quality on playback. Without a height the highest quality is downloaded.
- **Any source** — a Kinescope video id, a `kinescope.io` page / embed URL, or a direct HLS manifest (`.m3u8`; DASH `.mpd` on Android).
- **DRM offline** — Widevine offline license on Android, persistent FairPlay key on iOS. A protected video plays offline after the download.
- **Progress and library** — `updates` stream with progress and state; `getAllDownloads` / `getCompletedDownloads`, `removeDownload`.
- **Account catalog** — `getVideoCatalog` lists the videos of the API token's account (title, duration, poster). A video without DRM downloads by id or link with no token; on Android the token is also used for DRM licenses.
- **Background** — Android downloads in a foreground service with a notification; iOS uses a background download session that resumes after the app restarts.
- **Playback** — `KinescopeOfflinePlayer(contentId: …)` plays the file with the same native UI as online: fullscreen, PiP, settings.

```dart
final downloads = KinescopeOfflineDownload.instance;
await downloads.initialize(apiKey: 'your-kinescope-api-token'); // token: catalog and DRM

final qualities = await downloads.listDownloadQualities('yourVideoId');
final info = await downloads.downloadVideo(
  'yourVideoId',
  videoHeightPx: qualities.first.height,
  qualityHint: qualities.first.label,
);

downloads.updates.listen((update) => print(update.download.percent));

KinescopeOfflinePlayer(contentId: info.contentId);
```

Details: [Android](doc/android-native.md#offline-download--playback) · [iOS](doc/ios-native.md).

## Documentation

| | |
| --- | --- |
| [**Android (native)**](doc/android-native.md) | Setup, UI, PiP, orientation, offline / DRM, quality picker |
| [**iOS (native)**](doc/ios-native.md) | KinescopeSDK 1.0.5, fullscreen, live with DRM, PiP, DRM token, offline |
| [**Web (embed)**](doc/embed-webview.md) | iframe / JS player, embed parameters |
| [**Shared API**](doc/api.md) | `KinescopePlayerController`, shared `PlayerParameters` |
| [Changelog](CHANGELOG.md) | Release history |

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

Android setup (manifest, API key, JDK) → [doc/android-native.md](doc/android-native.md).

iOS setup (deployment target, SPM / CocoaPods, PiP) → [doc/ios-native.md](doc/ios-native.md).

> **iOS with CocoaPods:** `KinescopeSDK` is not on CocoaPods Trunk, so add this line to the `Runner` target in `ios/Podfile`, otherwise `pod install` fails:
>
> ```ruby
> pod 'KinescopeSDK', :git => 'https://github.com/kinescope/ios-kinescope-player.git', :tag => '1.0.5'
> ```
>
> With Swift Package Manager nothing extra is needed. Details → [doc/ios-native.md](doc/ios-native.md#setup).

## Quick start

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

## Example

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

## License

[Apache License, Version 2.0](https://www.apache.org/licenses/LICENSE-2.0)
