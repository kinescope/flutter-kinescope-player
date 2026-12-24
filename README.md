# Kinescope Player SDK Flutter (Dart)

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://kinescope.io/)

Flutter plugin for the [Kinescope](https://kinescope.io/) video player.

One Dart API (`KinescopePlayer` + `KinescopePlayerController`) on every platform.  
Under the hood there are **three implementations**:

| Part | Platforms | Engine |
| ---- | --------- | ------ |
| **Native** | Android | [`kotlin-kinescope-player` 0.1.24](https://github.com/kinescope/kotlin-kinescope-player) · ExoPlayer · native UI (fullscreen, PiP, settings, offline, DRM) |
| **Native** | iOS | [`ios-kinescope-player` 1.0.8](https://github.com/kinescope/ios-kinescope-player) · AVPlayer · native UI (fullscreen, PiP, settings, offline, DRM) |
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
- **Customization** — accent color, per-element visibility of the controls, controls auto-hide delay, no poster (`showPoster`), watermark, `preload`; on iOS also the preferred top quality.
- **Control from Dart** — play, pause, seek, volume, playback speed, fullscreen, switching videos in the same player with a start position (`load(id, startPosition:)`), status / time streams and an error stream on `KinescopePlayerController`; on iOS also quality, audio and subtitle tracks.

## Installation

```yaml
dependencies:
  flutter_kinescope_sdk: ^0.2.9
```

Requirements, platform setup, quick start → [Getting started](doc/getting-started.md).

## Documentation

| [**Android →**](doc/android-native.md) | [**iOS →**](doc/ios-native.md) | [**Web →**](doc/embed-webview.md) | [**All platforms →**](doc/api.md) |
| :---: | :---: | :---: | :---: |
| Native · ExoPlayer | Native · AVPlayer | Kinescope embed | Shared API: widget, controller, all parameters |

&nbsp;

| [**Getting started →**](doc/getting-started.md) | [**Example app →**](doc/example-app.md) | [**Changelog →**](CHANGELOG.md) |
| :---: | :---: | :---: |
| Requirements, platform setup, first player | Demo app: screens and how to run it | What changed in each version |

## License

[Apache License, Version 2.0](https://www.apache.org/licenses/LICENSE-2.0)
