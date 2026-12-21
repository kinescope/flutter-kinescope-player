# iOS — native player

Native side of the SDK: [`ios-kinescope-player` **1.0.8**](https://github.com/kinescope/ios-kinescope-player) (`KinescopeSDK`) via a `UiKitView`.

← [Home](../README.md) · [Android (native)](android-native.md) · [Web (embed)](embed-webview.md) · [Shared API](api.md)

---

## iOS player

| Feature | Flutter widget |
| ------- | --- |
| Native chrome (play/pause, seek, settings, quality) | ✓ |
| Fullscreen | ✓ native controller |
| Picture-in-Picture button | ✓ when the device supports it |
| `setVolume()` / mute | ✓ |
| Subtitles | settings menu in the native chrome |
| `drmAuthToken` | ✓ on the video metadata request |
| `referer` (domain restrictions) | ✓ SDK config, applied before load |
| Offline download / FairPlay through `KinescopeOfflineDownload` | ✓ |
| Offline playback | `KinescopeOfflinePlayer` plays the downloaded file |

`KinescopeOfflineDownload` lists qualities, downloads one HLS rendition with FairPlay, and reports progress at most twice a second. `KinescopeOfflinePlayer` plays the local file and keeps the rendition chosen at download time, so the settings gear shows that quality. Subtitles and chapters stay in the native player chrome when the video has them.

---

## Setup

Deployment target is **iOS 15**. The plugin supports both Swift Package Manager and CocoaPods. Pick the one your app uses.

| | Swift Package Manager (recommended) | CocoaPods |
| --- | --- | --- |
| What you do | Nothing beyond enabling SPM | Add one line to `ios/Podfile` |
| How `KinescopeSDK` 1.0.8 arrives | Flutter resolves it from git | From git via the `:git` / `:tag` line below |

### Swift Package Manager (recommended)

If your Flutter version has SPM on by default, there is nothing to do. Otherwise turn it on once:

```bash
flutter config --enable-swift-package-manager
```

Flutter then picks up the plugin's `Package.swift`, and `KinescopeSDK` **1.0.8** is resolved from git with no Podfile changes.

### CocoaPods

> **Required.** CocoaPods Trunk has only old `KinescopeSDK` versions and takes no new ones. Without the line below `pod install` stops with a version error (the plugin needs `KinescopeSDK` 1.0.8 or newer). Swift Package Manager needs no extra line.

In `ios/Podfile`, inside the existing `target 'Runner' do` block, keep what Flutter generated and add the `pod 'KinescopeSDK'` line:

```ruby
platform :ios, '15.0'

target 'Runner' do
  use_frameworks!

  flutter_install_all_ios_pods File.dirname(File.realpath(__FILE__))

  # Required by flutter_kinescope_sdk: KinescopeSDK is not on CocoaPods Trunk.
  pod 'KinescopeSDK', :git => 'https://github.com/kinescope/ios-kinescope-player.git', :tag => '1.0.8'
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
    end
  end
end
```

Then run `cd ios && pod install`.

`M3U8Parser` 1.1.x (1.2 renamed the product to `M3U8Kit`) and `SwiftProtobuf` declare an older minimum iOS. The `post_install` block keeps current Xcode from rejecting those targets.

When you upgrade `flutter_kinescope_sdk`, check the changelog: if the bundled `KinescopeSDK` version changes, update the `:tag` in your Podfile to match.

### Picture-in-Picture

The PiP button is in the player's "…" menu when the device supports PiP. iOS starts PiP only when the app's audio session has the `playback` category, and keeps it going in the background only with background audio. Without both the button does nothing.

1. Background audio in the app `Info.plist`:

```xml
<key>UIBackgroundModes</key>
<array>
  <string>audio</string>
</array>
```

2. The `playback` audio session, set once at launch in `ios/Runner/AppDelegate.swift`, as the KinescopeSDK example does:

```swift
import AVFoundation

override func application(
  _ application: UIApplication,
  didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
) -> Bool {
  DispatchQueue.global(qos: .userInitiated).async {
    try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
  }
  return super.application(application, didFinishLaunchingWithOptions: launchOptions)
}
```

`allowsBackgroundPlayback: true` or `nowPlaying: true` also switch the session to `playback`, so PiP works with them without step 2. The example app does both steps.

### API key

A public video plays without a dashboard token. Pass the token to `KinescopeOfflineDownload.initialize` when the app lists videos from the dashboard. `KinescopePlayer` itself does not need it.

---

## Online playback

`KinescopePlayer` with a `KinescopePlayerController`:

```dart
KinescopePlayer(
  controller: KinescopePlayerController(
    'yourVideoId',
    parameters: const PlayerParameters(
      autoplay: true,
      muted: true,
      loop: true,
    ),
  ),
  aspectRatio: 16 / 9,
)
```

Native player applies:

| `PlayerParameters` | KinescopeSDK |
| --- | --- |
| `autoplay`, `muted`, `loop`, `controls`, `playsinline` | player setup |
| `drmAuthToken` | `KinescopePlayerConfig(drmAuthToken:)` |
| `referer` | `KinescopeConfig(referer:)` |
| `t` | `KinescopePlayerConfig(startTime:)`, seconds, on every load |
| `dnt` | `KinescopePlayerConfig(doNotTrack:)`, no analytics events |
| `externalId` | `KinescopePlayerConfig(externalId:)`, sent as `Session.ExternalID` |
| `autopause` | `KinescopePlayerConfig(autopause:)`: pauses when another `autopause` player starts |
| `background` | `KinescopePlayerConfig(background:)`: autoplay, muted, loop, no controls |
| `autofocus` | `KinescopePlayerConfig(autofocus:)`: hardware keyboard (space, arrows) |
| `texttrack` | `true` turns on the first subtitle track, `false` turns subtitles off |
| `header` | `setShowsHeader(_:)` on the overlay: title and description at the top |
| `transparent` | `setTransparentBackground(_:)`: clear backdrop instead of black |
| `showDefaultPoster` | `setShowsDefaultPoster(_:)`: `false` leaves the view empty without a poster |
| `baseUrl` | `KinescopeConfig(endpoint:)` |
| `userAgent` | `KinescopeConfig(userAgent:)` |
| `preload` | `setPreload(_:)` after load: `true` → `auto`, `false` → `none` |
| `allowsBackgroundPlayback` | `KinescopePlayerConfig(allowsBackgroundPlayback:)` |
| `fullscreenOnRotate` | `setFullscreenOnRotate(_:)` |
| `nowPlaying` | `KinescopeVideoPlayer.isNowPlayingEnabled` |
| `controls: false` | no overlay and no control panel (`setOverlay(nil)`, `setControlPanel(nil)`), all option buttons off |
| `showPlayPauseButton` | `setShowsPlayPauseButton(_:)` on the overlay |
| `showOptionsButton`, `showFullscreenButton`, `showChaptersButton`, `showSubtitlesButton` | `disableOptions(_:)`: `.more` + `.settings`, `.fullscreen`, `.chapters`, `.subtitles` |
| `disableFiles` | `disableOptions(_:)` with `.attachments` |
| `accentColor` | timeline `setActiveColor(_:)` and overlay `setPlayBackgroundColor(_:)` |
| `keepScreenOn` | `UIApplication.shared.isIdleTimerDisabled` while the player is on screen |
| `showPoster`, `showPosterOnVideoChange`, `animateFullscreen` | `setShowsPoster(_:)`, `setShowsPosterOnVideoChange(_:)`, `setAnimatesFullscreen(_:)` on the layout (1.0.7) |
| `optionsCollapseTimeout` | `setOptionsCollapseTimeout(_:)` on the control panel (1.0.7); `Duration.zero` → `nil` |
| `controlsHideTimeout` | `setHideOnPlayTimeout(_:)` on the control panel; `Duration.zero` → `nil` |
| `keyboardShortcuts` | `KinescopePlayerView.keyboardShortcutsEnabled` |
| `speedbtn` | `KinescopePlayerView.showsPlaybackRateSetting`: `false` hides the speed row in settings |
| `maxVideoHeight` | `setMaximumVideoHeight(_:)` after load |
| `onCaptionSearchOpened` / `onCaptionSearchClosed` | `playerDidOpenCaptionSearch()` / `playerDidCloseCaptionSearch()` (1.0.7) |
| `showSeekBar`, `showTime` | `setShowsTimeline(_:)`, `setShowsTimeIndicator(_:)` on the control panel |
| `defaultPosterAsset`, `liveAwaitingCoverAsset` | `setDefaultPoster(_:)`, `setLiveAwaitingCover(_:)` from a Flutter asset |
| `onEnterFullScreen` / `onExitFullScreen` | native fullscreen |

`referer`, `baseUrl` and `userAgent` go to `KinescopeConfig`, which is global in the SDK: with several players on screen the last created one sets them.

`playsinline: false` opens native fullscreen once the video has loaded.

`controls: false` hides everything: play/pause, seek bar, time, header and option buttons. Drive the player from `KinescopePlayerController` (`play`, `pause`, `seekTo`, `enterFullscreen`, …).

### Fullscreen from code

```dart
controller.enterFullscreen();
controller.exitFullscreen();
if (controller.isFullscreen) { … }
```

Works with `controls: false` and `showFullscreenButton: false` too. `onEnterFullScreen` / `onExitFullScreen` fire as with the button.

KinescopeSDK 1.0.7 animates fullscreen: the video grows from its place on the page and shrinks back; a landscape video opened from a portrait page turns a quarter over the upright page, then the window switches to landscape. `animateFullscreen: false` switches at once.

The turn needs the app's orientation mask to follow the top view controller, as in the KinescopeSDK example app: fullscreen is presented over full screen, and only the app mask lets it change the orientation. `FlutterAppDelegate` has no `application(_:supportedInterfaceOrientationsFor:)`. Add it to `ios/Runner/AppDelegate.swift`:

```swift
import flutter_kinescope_sdk

// inside class AppDelegate: FlutterAppDelegate
override func application(
  _ application: UIApplication,
  supportedInterfaceOrientationsFor window: UIWindow?
) -> UIInterfaceOrientationMask {
  return FlutterKinescopeSdkPlugin.supportedInterfaceOrientations(for: window)
}
```

It returns the top view controller's orientations within the ones in `Info.plist`. Outside fullscreen the top controller is the Flutter view controller, so `SystemChrome.setPreferredOrientations` keeps working. Without it a landscape video turns over the page but the window stays upright, and the video is sideways in fullscreen and after it. If the app has no such method, the plugin also tries to add one at start, but adding it in `AppDelegate` is the reliable way.

`Info.plist` must allow landscape (`UIInterfaceOrientationLandscapeLeft` / `Right`) for landscape fullscreen.

In `Info.plist`, `UIViewControllerBasedStatusBarAppearance` must be `true` (or absent): the KinescopeSDK fullscreen controller hides the status bar itself. Older Flutter templates set it to `false`; then the status bar is left to the old `UIApplication` API, which is a no-op on iOS 27, and it flashes on and off in fullscreen and during the turn.

```xml
<key>UIViewControllerBasedStatusBarAppearance</key>
<true/>
```

Keep the Flutter screens portrait, as the KinescopeSDK example does with its screens:

```dart
if (defaultTargetPlatform == TargetPlatform.iOS) {
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
}
```

Fullscreen still turns to landscape: its own controller allows landscape, and the `AppDelegate` method above lets it decide. If the Flutter page itself may rotate, turning the phone rotates the page with a small player instead of opening fullscreen, and fullscreen does not close when the phone turns back upright. With the screen-rotation lock on the phone everything looks right, which hides the problem. Fullscreen is presented over the app's screens, so the Flutter navigation stack under it stays as it is. If Flutter removed or rebuilt the player while it was in fullscreen, the plugin moves the picture to the player now on screen when fullscreen closes, or pauses.

### Poster, "…" buttons, subtitles, caption search (1.0.7)

```dart
parameters: PlayerParameters(
  showPoster: true,                        // the video's poster before the picture (off by default)
  showPosterOnVideoChange: true,           // poster of the next video while it loads after load()
  optionsCollapseTimeout: Duration(seconds: 10),   // Duration.zero: keep the "…" buttons open
  onCaptionSearchOpened: () => hideMyOverlay(),
  onCaptionSearchClosed: () => showMyOverlay(),
),
```

`controller.reloadSubtitles()` loads the subtitle list again without restarting the video, for example after subtitles were added in Kinescope, and returns the track titles. Track names are in the device language; captions scale with the player and are larger in fullscreen.

### Controls, speed, quality, audio and subtitle tracks

```dart
parameters: PlayerParameters(
  controlsHideTimeout: Duration(seconds: 6),   // Duration.zero: controls stay until a tap
  speedbtn: false,                             // no speed row in settings
  maxVideoHeight: 720,                         // automatic quality up to 720p
  keyboardShortcuts: false,                    // no space / arrows from a hardware keyboard
),
```

From code, on iOS (Android and Web do nothing and return empty values):

```dart
controller.setPlaybackRate(1.5);
final rate = await controller.getPlaybackRate();

final qualities = await controller.getQualities();   // [auto, 1080p, 720p, …, audio]
controller.setQuality('720p');                         // or 'auto', 'audio'
final quality = await controller.getQuality();

final audio = await controller.getAudioTracks();       // empty with a single track
controller.setAudioTrack(1);

final subtitles = await controller.getSubtitles();
controller.enableSubtitles('en');                     // title or language code; null: first track
final current = await controller.getSelectedSubtitle();
controller.disableSubtitles();
```

| Flutter | KinescopeSDK |
| ------- | ------------ |
| `setPlaybackRate` / `getPlaybackRate` | `setSpeed(_:)` / `playbackSpeed` |
| `getQualities` / `getQuality` / `setQuality` | `availableQualities` / `selectedQuality` / `selectQuality(named:)` |
| `getAudioTracks` / `setAudioTrack` | `audioTracks` / `selectAudioTrack(at:)` |
| `getSubtitles` / `getSelectedSubtitle` | `subtitleTitles` / `selectedSubtitleTitle` |
| `enableSubtitles` / `disableSubtitles` | `enableSubtitles(_:)` / `disableSubtitles()` |

Qualities and subtitle tracks are known once the video has loaded: ask after the `ready` / `playing` status.

### Background playback and Lock Screen

```dart
parameters: const PlayerParameters(
  allowsBackgroundPlayback: true,
  nowPlaying: true,
),
```

The plugin switches the audio session to the `playback` category. The app needs the Audio background mode in `Info.plist` (the same `UIBackgroundModes` → `audio` key as in [Picture-in-Picture](#picture-in-picture)), otherwise iOS stops the sound in the background. Turn `nowPlaying` on for one player at a time.

### Hiding controls and own images

```dart
parameters: const PlayerParameters(
  accentColor: Color(0xFF6262FC),
  showPlayPauseButton: false,
  showChaptersButton: false,
  showSeekBar: false,
  showTime: false,
  fullscreenOnRotate: true,
  defaultPosterAsset: 'assets/poster.png',
  liveAwaitingCoverAsset: 'assets/live_soon.jpg',
),
```

The images are Flutter assets: list them under `flutter: assets:` in the app `pubspec.yaml`.

### Watermark

The watermark comes from the server: KinescopeSDK reads `sdk.watermark` from the video metadata and draws it over the picture, in fullscreen, with pinch zoom and offline. All its fields are applied:

| Field | |
| --- | --- |
| `text` | Text. Empty or blank: no watermark |
| `mode` | `random` moves the text around the frame every 6 seconds, `stripes` draws diagonal rows over the whole frame. Default `random` |
| `scale` | Text width as a share of the frame width. Default `0.25` |
| `display_timeout` | Blinking: a number (same show and hide time) or `{visible, hidden}`, in milliseconds |
| `color` | CSS colour `#RGB`, `#RGBA`, `#RRGGBB` or `#RRGGBBAA`. Default white at 40% |

It is set up in the Kinescope dashboard; no code is needed. `PlayerParameters.watermark` (`WatermarkParameters` with the same fields) is not used on iOS: KinescopeSDK has no API to set a watermark from code.

### DRM Authorization Backend

```dart
parameters: const PlayerParameters(
  drmAuthToken: 'your-jwt-or-token',
),
```

Passed as `drmAuthToken` on `KinescopePlayerConfig` before the first load.

### Screen lock

While video plays, iOS keeps the screen on by itself (`AVPlayer.preventsDisplaySleepDuringVideoPlayback`). It locks on the auto-lock timer when nothing plays: before a live broadcast starts, during a long stall, on pause, and with the **Audio** quality. `keepScreenOn: true` keeps the screen on all the time the player is on screen:

```dart
parameters: const PlayerParameters(keepScreenOn: true),
```

The app's own screen-lock setting comes back when the last such player is closed or hidden.

### First open after install

The first player after an install starts the iOS media services, decodes the player images and builds the native chrome, so it opens with a hitch. Start that work while the app is idle:

```dart
WidgetsBinding.instance.addPostFrameCallback((_) => KinescopeWarmup.start());
```

Call it once, from the first screen. It plays nothing. Judge launch speed in a release or profile build: a debug build is much slower on the first open.

### Live and protected live

Pass the live video id like any other. The native player treats a video as live when the metadata has `type: "live"` **or** a `live` object; a running broadcast can come with `type: "vod"`. Live plays from HLS only.

| Protection | iOS |
| --- | --- |
| `commercial` | FairPlay, the same as for VOD (protected live playback improved in 1.0.5). Check on a physical device: the simulator has no FairPlay |
| `free` | AVPlayer fetches the key from the `identity` key tag itself. Not checked yet for fMP4 `cbcs` live |

KinescopeSDK 1.0.5 detects live by the `live` object everywhere: Lock Screen and Control Center (`nowPlaying: true`) show a broadcast as live, without duration and seeking, and live hides chapters. Live has quality choice from the HLS master and **Audio**.

### Domain restrictions

If the video is limited to specific domains in the Kinescope dashboard, set a matching `Referer` before the player is created. The SDK default is `https://kinescope.io/`.

```dart
parameters: const PlayerParameters(
  referer: 'https://your-domain.com/',
),
```

---

## Native UI (1.0.7)

Chrome is drawn by `KinescopeSDK`, not a Flutter overlay.

| | |
| --- | --- |
| **Play / Pause** | Center control and the timeline |
| **Fullscreen** | Native fullscreen controller. Orientation follows the video |
| **Seek taps** | Double tap on the left or right half seeks 10 s; taps within 1.5 s add up |
| **Settings** | Quality (including **Audio** when the stream has a separate audio rendition), speed, scale. The gear stays plain below 720, shows **HD** from 720 through 1440, and **4K** from 2160. The cutoff is inside KinescopeSDK |
| **Subtitles** | Own button when the video has them, and a row in settings |
| **Chapters** | Own button when the video has them |
| **PiP** | System PiP button when `AVPictureInPictureController` is available |

Flutter `onEnterFullScreen` / `onExitFullScreen` run when that native fullscreen controller is presented or dismissed. Back leaves fullscreen before the route pops.

`onEnterPictureInPicture` / `onExitPictureInPicture` are not called on iOS. PiP is the button in the native chrome.
