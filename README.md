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

Requirements, platform setup, quick start → [Getting started](doc/getting-started.md).

## Documentation

### Android

Native player · [`kotlin-kinescope-player` 0.1.23](https://github.com/kinescope/kotlin-kinescope-player) · full guide → [android-native.md](doc/android-native.md)

| Section | Topic | What's inside |
| --- | --- | --- |
| **Getting started** | [Requirements & quick start](doc/getting-started.md#android) | Versions, install, first video |
|  | [Setup](doc/android-native.md#setup) | Everything the app needs before the first build |
|  | [API key](doc/android-native.md#1-api-key-offline--drm) | Token for the catalog, offline and DRM |
|  | [Manifest](doc/android-native.md#2-manifest) | Download permissions, PiP, `configChanges` |
|  | [JDK 17](doc/android-native.md#3-jdk-17) | Java version for the Gradle build |
|  | [Shorts](doc/android-native.md#4-shorts) | Separate native artifact, not used by the plugin |
|  | [Example app](doc/example-app.md) | Demo screens and the API token card |
| &nbsp; | | |
| **Player** | [Online playback](doc/android-native.md#online-playback) | `KinescopePlayer` on Android, Back handling |
|  | [Parameters](doc/android-native.md#playerparameters-on-android) | What each `PlayerParameters` field does on Android |
|  | [Fullscreen](doc/android-native.md#fullscreen) | From code, on rotation, orientation |
|  | [UI customization](doc/android-native.md#ui-customization) | Accent color, show / hide single controls |
|  | [Watermark](doc/android-native.md#watermark) | `WatermarkParameters` and the dashboard watermark |
|  | [Preload](doc/android-native.md#preload) | Metadata only until the first play |
|  | [Errors](doc/android-native.md#errors) | `controller.errors`: load failed, DRM not supported |
|  | [Versions](doc/android-native.md#versions) | Plugin and native SDK versions at runtime |
|  | [Native UI](doc/android-native.md#native-ui-0123) | Controls drawn by the native SDK |
| &nbsp; | | |
| **Live & DRM** | [Live and protected live](doc/android-native.md#live) | Live badge, start time, Widevine over HLS (7.1+) |
|  | [DRM Authorization Backend](doc/android-native.md#drm-authorization-backend) | `drmAuthToken` |
|  | [Domain restrictions](doc/android-native.md#domain-restrictions) | `referer` for allow-listed domains |
| &nbsp; | | |
| **Offline** | [Offline quick start](doc/getting-started.md#offline-quick-start) | Pick a quality, download, play |
|  | [Download & offline playback](doc/android-native.md#offline-download--playback) | Qualities, links, progress, library, Widevine offline |

### iOS

Native player · [`ios-kinescope-player` 1.0.5](https://github.com/kinescope/ios-kinescope-player) · full guide → [ios-native.md](doc/ios-native.md)

| Section | Topic | What's inside |
| --- | --- | --- |
| **Getting started** | [Requirements & quick start](doc/getting-started.md#ios) | Versions, install, first video |
|  | [Setup](doc/ios-native.md#setup) | Everything the app needs before the first build |
|  | [Swift Package Manager](doc/ios-native.md#swift-package-manager-recommended) | Recommended, no Podfile changes |
|  | [CocoaPods](doc/ios-native.md#cocoapods) | The extra `KinescopeSDK` line in the Podfile |
|  | [Picture-in-Picture](doc/ios-native.md#picture-in-picture) | `UIBackgroundModes` → `audio` |
|  | [API key](doc/ios-native.md#api-key) | Token for the catalog and offline |
|  | [First open after install](doc/ios-native.md#first-open-after-install) | `KinescopeWarmup` for a fast first player |
|  | [Example app](doc/example-app.md) | Demo screens and the API token card |
| &nbsp; | | |
| **Player** | [Online playback](doc/ios-native.md#online-playback) | `KinescopePlayer` on iOS, parameters |
|  | [Fullscreen from code](doc/ios-native.md#fullscreen-from-code) | `enterFullscreen` / `exitFullscreen` |
|  | [Hiding controls](doc/ios-native.md#hiding-controls-and-own-images) | Single controls, own poster and live cover |
|  | [Watermark](doc/ios-native.md#watermark) | Dashboard watermark |
|  | [Background playback](doc/ios-native.md#background-playback-and-lock-screen) | Sound in the background, Lock Screen |
|  | [Screen lock](doc/ios-native.md#screen-lock) | `keepScreenOn` |
|  | [Native UI](doc/ios-native.md#native-ui-105) | Controls drawn by the native SDK |
| &nbsp; | | |
| **Live & DRM** | [Live and protected live](doc/ios-native.md#live-and-protected-live) | Live badge, FairPlay live |
|  | [DRM Authorization Backend](doc/ios-native.md#drm-authorization-backend) | `drmAuthToken` |
|  | [Domain restrictions](doc/ios-native.md#domain-restrictions) | `referer` for allow-listed domains |
| &nbsp; | | |
| **Offline** | [Offline quick start](doc/getting-started.md#offline-quick-start) | Pick a quality, download, play |
|  | [Download & FairPlay](doc/ios-native.md#ios-player) | HLS download, FairPlay keys, offline player |

### Web

Kinescope embed (iframe / JS API) · full guide → [embed-webview.md](doc/embed-webview.md)

| Section | Topic | What's inside |
| --- | --- | --- |
| **Getting started** | [Requirements & quick start](doc/getting-started.md#web) | No setup, first video |
|  | [Not available on Web](doc/embed-webview.md#not-available-here) | What only the native players have |
| &nbsp; | | |
| **Player** | [Playback](doc/embed-webview.md#playback) | `KinescopePlayer` on Web |
|  | [Embed parameters](doc/embed-webview.md#useful-embed-parameters) | `PlayerParameters` passed to the embed |
|  | [Events & controller](doc/embed-webview.md#events--controller) | Status, time, controller methods |

### All platforms

| Section | Topic | What's inside |
| --- | --- | --- |
| **Shared API** | [KinescopePlayer](doc/api.md#kinescopeplayer) | The widget |
|  | [Controller methods](doc/api.md#available-methods) | Play, pause, seek, volume, fullscreen, streams |
|  | [All PlayerParameters](doc/api.md#all-parameters) | Every parameter with platform support |
|  | [Platform notes](doc/api.md#platform-notes) | Differences between platforms |
| &nbsp; | | |
| **Guides** | [Getting started](doc/getting-started.md) | Install and set up all platforms |
|  | [Example app](doc/example-app.md) | How to run it, what each screen shows |
|  | [Changelog](CHANGELOG.md) | Release history |

## License

[Apache License, Version 2.0](https://www.apache.org/licenses/LICENSE-2.0)
