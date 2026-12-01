# Getting started

Install the plugin, set up each platform and play the first video.

← [Home](../README.md) · [Android](android-native.md) · [iOS](ios-native.md) · [Web](embed-webview.md) · [Shared API](api.md) · [Example app](example-app.md)

---

## Installation

```yaml
dependencies:
  flutter_kinescope_sdk: ^0.2.7
```

## Requirements

| | |
| --- | --- |
| Flutter | `>= 3.35.0` |
| Dart | `>= 3.9.0 < 4.0.0` |
| Android | `minSdk 24`, **JDK 17** · protected live (Widevine over HLS) needs Android 7.1+ |
| iOS | Swift, **iOS 15**, Xcode · Swift Package Manager **or** CocoaPods (one extra Podfile line, see below) |

## Platform setup

### Android

Manifest (PiP, `configChanges`), JDK 17 and the API token for offline / DRM → [Android setup](android-native.md#setup).

### iOS

Deployment target, SPM / CocoaPods, PiP and background audio → [iOS setup](ios-native.md#setup).

With Swift Package Manager nothing extra is needed.

With CocoaPods, `KinescopeSDK` is not on CocoaPods Trunk, so add this line to the `Runner` target in `ios/Podfile`, otherwise `pod install` fails:

```ruby
pod 'KinescopeSDK', :git => 'https://github.com/kinescope/ios-kinescope-player.git', :tag => '1.0.5'
```

Details → [iOS setup](ios-native.md#setup).

### Web

No setup. The player is the Kinescope embed → [Web](embed-webview.md).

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

Same widget everywhere: native player on Android and iOS, embed on Web. Methods and parameters → [Shared API](api.md).

## Offline quick start

Android and iOS.

```dart
final downloads = KinescopeOfflineDownload.instance;
await downloads.initialize(apiKey: 'your-kinescope-api-token'); // catalog and DRM

final qualities = await downloads.listDownloadQualities('yourVideoId');
final info = await downloads.downloadVideo(
  'yourVideoId',
  videoHeightPx: qualities.first.height,
  qualityHint: qualities.first.label,
);

downloads.updates.listen((update) => print(update.download.percent));

KinescopeOfflinePlayer(contentId: info.contentId);
```

Details → [Android offline](android-native.md#offline-download--playback) · [iOS offline](ios-native.md#ios-player).
