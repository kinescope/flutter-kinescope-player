# Changelog


## 0.2.8

iOS player updated to **ios-kinescope-player 1.0.8** (`KinescopeSDK`). Android is unchanged.

### iOS

**KinescopeSDK 1.0.8**

- Turning the phone to landscape over the Flutter page (kept portrait) opens fullscreen with the same turn animation as the fullscreen button
- Leaving fullscreen: the video turns, shrinks and moves to its place in one motion, waiting until Flutter has laid the page out (no jump at the end, no float up from the middle of the screen)
- Captions are hidden while fullscreen opens and closes and fade in once the player has landed
- The home indicator is asked hidden as soon as fullscreen opens and after every turn

**KinescopeSDK 1.0.7**

- Fullscreen animates: the video grows from its place and shrinks back, turning a quarter for a landscape video; it is presented over the app's screens, so the Flutter navigation stack stays as it is
- Subtitle track names in the device language; captions scale with the player and are larger in fullscreen; a malformed subtitle track no longer drops the whole list
- The next video loaded into the same player stays black until its first frame (no flash of the old picture)
- Faster start; the FairPlay certificate is fetched once per app run
- Fixes: no black flash or crash on leaving fullscreen, rotation no longer breaks the fullscreen picture, the "…" buttons stay open while you pick one, the replay button survives fullscreen at the end, controls hide when playback starts from code, the watermark and control gradients follow the player when it is resized

**New in `PlayerParameters` (iOS)**

- `showPoster`: the video's poster (preview) before the picture. **Off by default** in the plugin: the player stays black until the first frame; `showPoster: true` brings the poster back
- `showPosterOnVideoChange`: the next video's poster while it loads after `load()`
- `animateFullscreen`: `false` switches fullscreen without animation
- `optionsCollapseTimeout`: how long the buttons behind "…" stay open (default 5 s, `Duration.zero` keeps them open)
- `onCaptionSearchOpened`, `onCaptionSearchClosed`
- `controlsHideTimeout`: how long the controls stay during playback (default 3 s, `Duration.zero` keeps them until a tap)
- `keyboardShortcuts`: `false` turns off space and arrows from a hardware keyboard
- `maxVideoHeight`: preferred top quality, for example `720`
- `speedbtn` now applies on iOS: `false` hides the speed row in settings

**New API**

- `KinescopePlayerController` (iOS; Android and Web do nothing and return empty values): `setPlaybackRate()` / `getPlaybackRate()`, `getQualities()` / `getQuality()` / `setQuality()`, `getAudioTracks()` / `setAudioTrack()`, `getSubtitles()` / `getSelectedSubtitle()` / `enableSubtitles()` / `disableSubtitles()`
- `KinescopePlayerController.reloadSubtitles()`: loads the subtitle list again without restarting the video, returns track titles (iOS; an empty list on Android and Web)

**Fixes**

- Fullscreen closed after Flutter removed or rebuilt the player: the picture moves to the player now on screen, or playback pauses
- The fullscreen turn of a landscape video stayed sideways in a Flutter app: the window did not switch to landscape. Like the KinescopeSDK example, the app orientation mask has to follow the top view controller. **Add to `ios/Runner/AppDelegate.swift`:** `application(_:supportedInterfaceOrientationsFor:)` returning `FlutterKinescopeSdkPlugin.supportedInterfaceOrientations(for: window)` (see `doc/ios-native.md`). The example app does; the plugin also tries to add it at start when the app has none
- Keep the Flutter screens portrait on iOS (`SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])`), as the KinescopeSDK example does: otherwise, with rotation unlocked, turning the phone rotated the page instead of opening fullscreen, and fullscreen did not close when the phone turned back. The example app does this on iOS
- The status bar showed up on and off in fullscreen and during the turn: the example `Info.plist` had `UIViewControllerBasedStatusBarAppearance` = `false`, so the KinescopeSDK fullscreen controller could not hide it. Set it to `true` in the app (see `doc/ios-native.md`); the example does
- The status bar flashed when fullscreen opened: the plugin changed it from Flutter (`SystemChrome.setEnabledSystemUIMode`) while KinescopeSDK hid it in its fullscreen controller. The plugin no longer touches the status bar on iOS (those calls are no-ops on iOS 27 anyway)
- Leaving fullscreen with a landscape video left the inline player turned a quarter and sized for landscape (KinescopeSDK 1.0.7 returns the view with its rotation when the Flutter page relaid out meanwhile). The plugin puts it back upright and fills the platform view
- The white home indicator stayed over the video in fullscreen: iOS took the setting from the `FlutterViewController` under the fullscreen screen. The plugin asks the Flutter engine to hide it while a player is in fullscreen and shows it again after
- The PiP button did nothing in the example: iOS starts PiP only with the `playback` audio session. The example `AppDelegate` sets it at launch, as the KinescopeSDK example does; `doc/ios-native.md` shows how
- CocoaPods: the plugin now requires `KinescopeSDK` 1.0.8 or newer. Without the `:git` line in the Podfile, `pod install` stops with a clear version error instead of building the old Trunk version and failing with `Cannot find 'KinescopeApiHelper' in scope`

**Install**

- Swift Package Manager is recommended. With CocoaPods: `pod 'KinescopeSDK', :git => 'https://github.com/kinescope/ios-kinescope-player.git', :tag => '1.0.8'`

## 0.2.7

Android player updated to **kotlin-kinescope-player 0.1.23**, iOS player to **ios-kinescope-player 1.0.5** (`KinescopeSDK`). 0.2.6 shipped 0.1.5 and 1.0.3.

### Android — dependency

- Native dependency `io.kinescope:kotlin-kinescope-player:0.1.23`. Since native 0.1.22 Shorts is now a separate artifact (`kotlin-kinescope-shorts`); the plugin does not use the Shorts feed, so it is **not** added — smaller APK
- Offline download / DRM classes moved to `io.kinescope.sdk.download` inside the native SDK. Storage did not change — downloads and offline licenses made with 0.2.6 keep working

### Android — new

- Protected live broadcasts (Widevine over HLS) play — native 0.1.23. Needs Android 7.1 (API 25)+. The inline player switches to a `SurfaceView` for them (the secure decoder draws nothing into a `TextureView`: sound without picture until fullscreen); PiP does the same
- `KinescopePlayerController.errors` — stream of `KinescopePlayerError`: `LOAD_FAILED`, `DRM_NOT_SUPPORTED` (protected HLS below Android 7.1). Load errors used to be lost
- `PlayerParameters.showLiveAwaitingCover` — live awaiting cover before a scheduled broadcast. Off by default
- `KinescopeSdkInfo.pluginVersion`, `KinescopeSdkInfo.nativeSdkVersion()`
- `KinescopeOfflineDownload.setApiKey()` — replace or clear the API token at runtime
- `KinescopeCatalogVideo.subtitle`, `KinescopeCatalogVideo.posterUrl`
- Fullscreen from code: `KinescopePlayerController.enterFullscreen()`, `exitFullscreen()`, `isFullscreen`. Works with `controls: false`; fires `onEnterFullScreen` / `onExitFullScreen`
- `PlayerParameters.fullscreenOnRotate` — enter / exit fullscreen when the device rotates (landscape videos only, respects the auto-rotate lock). Off by default
- UI customization: `accentColor`; per-element flags `showPlayPauseButton`, `showSeekBar`, `showTime`, `showOptionsButton`, `showFullscreenButton`, `showChaptersButton`, `showSubtitlesButton`
- Watermark: `WatermarkParameters` is drawn over the picture in inline, fullscreen, PiP and offline players with all fields (`text`, `mode`, `scale`, `displayTimeout`, `color`), the same way as kotlin-kinescope-player draws the dashboard watermark. A watermark set in the Kinescope dashboard is drawn by the native player — no code needed

### Android — fixes

- Control bar laid out for the old width after rotation or leaving fullscreen (fullscreen button not at the edge, short timeline): the chrome is laid out again after Flutter resizes the view
- Screen no longer dims during playback (`keepScreenOn` while playing, live included)
- Live on air with autoplay: no poster flash before the first frame (the default stand-in, then the poster with the live badge). Scheduled broadcasts keep the poster
- Black picture with a Play button while the video plays, and a flickering play/pause icon on pause: a view attached to an already playing player never learned that playback had started. `autoplay` now starts once the view is attached, and a recreated view takes over the state of the previous one (`switchTargetView`)
- The native view is created after the first load, so protected live gets its `SurfaceView` right away instead of a `TextureView` view that drew the poster and live badge before being recreated
- Per-element chrome flags are kept after `refreshPlayerChrome()` (the native legacy sync reset them from `controls`)

### Android — web embed parameters now applied natively

- `t`, `preload`, `background`, `header`, `transparent`, `autofocus`, `autopause`, `speedbtn`, `disableFiles`, `dnt`, `externalId`, `baseUrl`, `userAgent`. Before, they worked only on Web
- `preload: false` loads only metadata (duration, poster) until the first play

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
- `showPlayPauseButton`, `showSeekBar`, `showTime`, `showOptionsButton`, `showFullscreenButton`, `showChaptersButton`, `showSubtitlesButton`: hide single elements (same flags as Android)
- `accentColor`: seek bar and play button color (same parameter as Android)
- `fullscreenOnRotate`: fullscreen on landscape rotation, apart from the fullscreen button; `false` turns rotation off (unset follows the button)
- `allowsBackgroundPlayback`, `nowPlaying`: sound in the background, Lock Screen and Control Center controls (needs `audio` in `UIBackgroundModes`)
- `keepScreenOn`: the screen stays on while the player is on screen, also paused, buffering or before a live broadcast starts

**New API**

- `KinescopePlayerController.enterFullscreen()`, `exitFullscreen()`, `isFullscreen` on iOS too (same API as Android)
- `KinescopeWarmup.start()`: one-time native start-up work before the first player, so the first open after install has no hitch
- `KinescopeOfflineDownload.setApiKey()` on iOS: a blank value drops the API key
- `KinescopeSdkInfo.nativeSdkVersion()` returns the KinescopeSDK version on iOS
- `KinescopeCatalogVideo.posterUrl` and `subtitle` on iOS

**Fixes**

- Back in the saved-video player could do nothing: fullscreen events of one player reached another. Events now name their player, and a stale fullscreen flag no longer swallows Back
- New token no longer re-attaches downloads (KinescopeSDK 1.0.5 keeps the downloaders)

**Install**

- Swift Package Manager is recommended. With CocoaPods add to `ios/Podfile`: `pod 'KinescopeSDK', :git => 'https://github.com/kinescope/ios-kinescope-player.git', :tag => '1.0.5'` (KinescopeSDK is not on CocoaPods Trunk)

### Shared

- `WatermarkParameters`: the same fields as the Kinescope watermark — `text`, `mode`, `scale`, `displayTimeout` (`WatermarkDisplayTimeout`), `color`. Web passes them all to the embed; Android draws them all, the same way as kotlin-kinescope-player draws the dashboard watermark; iOS draws the watermark configured in Kinescope with all these fields

### Example app

- Same UI as the native demo app (0.1.23): header, API token card, sections (Playback, Player features, Protected content), SDK versions
- The API token is entered in the app and stored on the device (`shared_preferences`) — no longer in the code
- New screens: Playlist (videos of the token's account, reloads as soon as the token is entered or changed), Live, Subtitles, Chapters, Custom Player, DRM
- Saved videos opens without a token: download by link always works, the account catalog appears once a token is set
- Removed the hard-coded API token from the example
- Example requires Dart 3.9 / Flutter 3.35, same as the plugin
- iOS: Playlist and Saved videos work on iOS too; `KinescopeWarmup.start()` on the home screen; Live keeps the screen on (`keepScreenOn`); DRM is FairPlay (physical device); Kinescope app icon

### Docs

- `doc/android-native.md` rewritten for the native Android player; `doc/api.md` updated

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
