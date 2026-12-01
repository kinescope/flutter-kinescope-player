# Flutter Kinescope SDK

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://kinescope.io/)

Flutter plugin for the [Kinescope](https://kinescope.io/) video player.

One Dart API (`KinescopePlayer` + `KinescopePlayerController`) on every platform.  
Under the hood there are **three implementations**:

| Part | Platforms | Engine |
| ---- | --------- | ------ |
| **Native** | Android | [`kotlin-kinescope-player` 0.1.5](https://github.com/kinescope/kotlin-kinescope-player) · ExoPlayer · native UI (fullscreen, PiP, settings, offline, DRM) |
| **Native** | iOS | [`ios-kinescope-player` 1.0.5](https://github.com/kinescope/ios-kinescope-player) · AVPlayer · native UI (fullscreen, PiP, settings, offline) |
| **Embed** | Web | Kinescope iframe / JS API |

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
  flutter_kinescope_sdk: ^0.2.6
```

| | |
| --- | --- |
| Flutter | `>= 3.35.0` |
| Dart | `>= 3.9.0 < 4.0.0` |
| Android | `minSdk 24`, **JDK 17** |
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

The home screen is the same stand layout as the native demo apps: an **API token** card on top, demo screens in sections (Playback, Player features, Protected content), versions at the bottom.

| Section | Screens |
| --- | --- |
| Playback | Playlist (API: videos of your account, the first one starts on open), Player (controller buttons, status and time updates), Live (stream by id, including DRM) |
| Player features | Subtitles, Chapters, Player options (controls, hidden elements, accent color, fullscreen from code) |
| Protected content | DRM (FairPlay on iOS needs a physical device), Saved videos (API) |

The API key is entered on the device (**ENTER** / **CHANGE** on the token card) and kept there; **Clear** removes it (on iOS the plugin drops it too). Until a key is saved, the build default from `--dart-define=KINESCOPE_API_KEY=...` is used.

## License

[Apache License, Version 2.0](https://www.apache.org/licenses/LICENSE-2.0)
