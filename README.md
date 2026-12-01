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

**Pick your platform:** [Android](#android) · [iOS](#ios) · [Web](#web) · [All platforms](#all-platforms)

### Android

Native player · [`kotlin-kinescope-player` 0.1.23](https://github.com/kinescope/kotlin-kinescope-player) · full guide → [android-native.md](doc/android-native.md)

| Section | Links |
| --- | --- |
| **Getting started** | [Requirements & quick start](doc/getting-started.md#android) · [Setup](doc/android-native.md#setup) · [API key](doc/android-native.md#1-api-key-offline--drm) · [Manifest](doc/android-native.md#2-manifest) · [JDK 17](doc/android-native.md#3-jdk-17) · [Example app](doc/example-app.md) |
| **Player** | [Online playback](doc/android-native.md#online-playback) · [Parameters](doc/android-native.md#playerparameters-on-android) · [Fullscreen](doc/android-native.md#fullscreen) · [UI customization](doc/android-native.md#ui-customization) · [Watermark](doc/android-native.md#watermark) · [Preload](doc/android-native.md#preload) · [Errors](doc/android-native.md#errors) · [Native UI](doc/android-native.md#native-ui-0123) |
| **Live & DRM** | [Live and protected live](doc/android-native.md#live) · [DRM Authorization Backend](doc/android-native.md#drm-authorization-backend) · [Domain restrictions](doc/android-native.md#domain-restrictions) |
| **Offline** | [Offline quick start](doc/getting-started.md#offline-quick-start) · [Download & offline playback](doc/android-native.md#offline-download--playback) |

### iOS

Native player · [`ios-kinescope-player` 1.0.5](https://github.com/kinescope/ios-kinescope-player) · full guide → [ios-native.md](doc/ios-native.md)

| Section | Links |
| --- | --- |
| **Getting started** | [Requirements & quick start](doc/getting-started.md#ios) · [Setup](doc/ios-native.md#setup) · [Swift Package Manager](doc/ios-native.md#swift-package-manager-recommended) · [CocoaPods](doc/ios-native.md#cocoapods) · [Picture-in-Picture](doc/ios-native.md#picture-in-picture) · [API key](doc/ios-native.md#api-key) · [Example app](doc/example-app.md) |
| **Player** | [Online playback](doc/ios-native.md#online-playback) · [Fullscreen from code](doc/ios-native.md#fullscreen-from-code) · [Hiding controls](doc/ios-native.md#hiding-controls-and-own-images) · [Watermark](doc/ios-native.md#watermark) · [Background playback](doc/ios-native.md#background-playback-and-lock-screen) · [Screen lock](doc/ios-native.md#screen-lock) · [First open](doc/ios-native.md#first-open-after-install) · [Native UI](doc/ios-native.md#native-ui-105) |
| **Live & DRM** | [Live and protected live](doc/ios-native.md#live-and-protected-live) · [DRM Authorization Backend](doc/ios-native.md#drm-authorization-backend) · [Domain restrictions](doc/ios-native.md#domain-restrictions) |
| **Offline** | [Offline quick start](doc/getting-started.md#offline-quick-start) · [Download & FairPlay](doc/ios-native.md#ios-player) |

### Web

Kinescope embed (iframe / JS API) · full guide → [embed-webview.md](doc/embed-webview.md)

| Section | Links |
| --- | --- |
| **Getting started** | [Requirements & quick start](doc/getting-started.md#web) · [Not available on Web](doc/embed-webview.md#not-available-here) |
| **Player** | [Playback](doc/embed-webview.md#playback) · [Embed parameters](doc/embed-webview.md#useful-embed-parameters) · [Events & controller](doc/embed-webview.md#events--controller) |

### All platforms

| Section | Links |
| --- | --- |
| **Shared API** | [KinescopePlayer](doc/api.md#kinescopeplayer) · [Controller methods](doc/api.md#available-methods) · [All PlayerParameters](doc/api.md#all-parameters) · [Platform notes](doc/api.md#platform-notes) |
| **Guides** | [Getting started](doc/getting-started.md) · [Example app](doc/example-app.md) · [Changelog](CHANGELOG.md) |

## License

[Apache License, Version 2.0](https://www.apache.org/licenses/LICENSE-2.0)
