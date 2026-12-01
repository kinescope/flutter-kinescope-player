# Changelog


## 0.2.7

iOS player on **ios-kinescope-player 1.0.5** (`KinescopeSDK`). Android is unchanged in this section.

### iOS

**KinescopeSDK 1.0.5**

- Native player moved from 1.0.3 to 1.0.5 (Swift Package Manager and the CocoaPods Podfile line: `:tag => '1.0.5'`)
- Watermark set in the Kinescope dashboard is drawn by the native player. `PlayerParameters.watermark` is not used on iOS
- Live is detected by the `live` object in the metadata, not only by `type: "live"`: live indicator, no chapters, Lock Screen shows a live item. Live has quality choice and **Audio**; protected live (FairPlay) playback improved
- Settings menu: **Audio** quality; double tap on a half seeks 10 s

**Behavior changes**

- `controls: false` now hides everything: play/pause, seek bar, time, header and every option button, the same as on Android. Before, only the option buttons were hidden
- Leaving fullscreen uses `exitFullscreen()` (KinescopeSDK 1.0.4 no longer toggles `enterFullscreen()`)

**New in `PlayerParameters` (iOS)**

- Web embed parameters now applied natively: `t`, `dnt`, `externalId`, `autopause`, `background`, `autofocus`, `header`, `transparent`, `baseUrl`, `userAgent`, `preload`, `disableFiles`
- `texttrack`: `true` turns on the first subtitle track, `false` turns subtitles off
- `showDefaultPoster`, `defaultPosterAsset`, `liveAwaitingCoverAsset`: built-in poster on or off, your own poster and live cover from Flutter assets
- `showPlayPauseButton`, `showTimeline`, `showTimeIndicator`, `showOptionsButton`, `showFullscreenButton`, `showChaptersButton`, `showSubtitlesButton`: hide single elements
- `accentColor`: seek bar and play button color
- `fullscreenOnRotate`: fullscreen on landscape rotation, apart from the fullscreen button
- `allowsBackgroundPlayback`, `nowPlaying`: sound in the background, Lock Screen and Control Center controls (needs `audio` in `UIBackgroundModes`)
- `keepScreenOn`: the screen stays on while the player is on screen, also paused, buffering or before a live broadcast starts

**New API**

- `KinescopePlayerController.enterFullscreen()`, `exitFullscreen()`, `isFullscreen` (iOS; no-op on Android and Web)
- `KinescopeWarmup.start()`: one-time native start-up work before the first player, so the first open after install has no hitch
- `KinescopeOfflineDownload.clearApiKey()`: drops the API key
- `KinescopeCatalogVideo.posterUrl`

**Fixes**

- Back in the saved-video player could do nothing: fullscreen events of one player reached another. Events now name their player, and a stale fullscreen flag no longer swallows Back
- New token no longer re-attaches downloads (KinescopeSDK 1.0.5 keeps the downloaders)

**Install**

- Swift Package Manager is recommended. With CocoaPods add to `ios/Podfile`: `pod 'KinescopeSDK', :git => 'https://github.com/kinescope/ios-kinescope-player.git', :tag => '1.0.5'` (KinescopeSDK is not on CocoaPods Trunk)

**Example app**

- Stand home screen like the native demo apps: API token card (entered on the device), Playlist, Player, Live, Subtitles, Chapters, Player options, DRM, Saved videos
- Kinescope app icon on iOS

## 0.2.6

Android player aligned with **kotlin-kinescope-player 0.1.5**. iOS player switched from the WKWebView embed to **ios-kinescope-player 1.0.3** (`KinescopeSDK`).

### iOS

- Native `UiKitView` player: play, pause, stop, seek, volume, mute, status and time updates
- `PlayerParameters` on iOS: `autoplay`, `muted`, `loop`, `controls`, `playsinline`, `drmAuthToken`, `referer`
- Fullscreen uses the native controller; Back leaves fullscreen before the route pops
- Offline download and playback use the same `KinescopeOfflineDownload` / `KinescopeOfflinePlayer` API as Android
- Offline playback keeps the rendition chosen at download time, so the gear shows that quality
- Download progress updates at most twice per second per video- Docs: `doc/ios-native.md`. Web embed stays in `doc/embed-webview.md`

### Android and shared

- Native Android dependency `kotlin-kinescope-player` `0.1.5`
- Example menu: Subtitles, Chapters, and Offline viewing
- `PlayerParameters.drmAuthToken` — Authorization Backend token (Android native options; iOS metadata request; Web `?drmauthtoken=` on the video URL)
- `PlayerParameters.showDefaultPoster` — opt out of the built-in default poster (Android)
- `PlayerParameters.referer` — HTTP Referer for **domain restrictions** (Android `setReferer` / options; iOS `KinescopeConfig`; default remains `https://kinescope.io/`)
- Offline library UI: in-progress downloads with progress; optimistic remove hides Media3 `removing` rows
- DRM download probe: release metadata player early, serialize Widevine probes; license-acquire timeout frees the probe queue if the CDM callback never returns
- Multiple offline PlatformViews: hide/exitFullscreen target a single `contentId` (no longer broadcast to every session)
- PiP orphan teardown: null-safe detach after dispose during PiP so `release()` still runs
- Docs: `doc/api.md`, `doc/android-native.md` (DRM auth + domain restrictions)

## 0.2.4

- fix mobile html

## 0.2.3

- Added `KinescopePlayerController` with stream providing `KinescopePlayerTimeUpdate`

## 0.2.2

- Add player parameters: `onEnterFullScreen`, `onExitFullScreen`

## 0.2.1

- fix base url ios

## 0.2.0

- change webview_flutter
- drm web

## 0.1.10

- fix live seek

## 0.1.9

- fix ios

## 0.1.8

- update web html

## 0.1.7

- update flutter_inappwebview 6.1.5

## 0.1.6

- Android PROTECTED_MEDIA_ID
- Add player parameters: `baseUrl`

## 0.1.5

- update flutter_inappwebview 6
- fix build web

## 0.1.4

- Add player parameters: `disableFiles`, `watermark`

## 0.1.3

- Update player parameters.

## 0.1.2

- Added more player parameters.

## 0.1.1

- Added parameter `userAgent` for able override default UserAgent.

## 0.1.0

- Added `KinescopePlayerController` with stream providing `KinescopePlayerStatus` and some methods to control video playback.

## 0.0.1

- **Initial Release:** introduce `flutter_kinescope_sdk` with `KinescopePlayer` widget and `PlayerParameters` for initial player setup.
