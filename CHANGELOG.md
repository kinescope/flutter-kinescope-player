# Changelog


## 0.2.7

Android player updated to **kotlin-kinescope-player 0.1.23** (0.2.6 shipped 0.1.5).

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
- Watermark: `WatermarkParameters` (`random` / `stripes`) is drawn over the picture in inline, fullscreen, PiP and offline players. A watermark set in the Kinescope dashboard is drawn by the native player — no code needed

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

### Example app

- Same UI as the native demo app (0.1.23): header, API token card, sections (Playback, Player features, Protected content), SDK versions
- The API token is entered in the app and stored on the device (`shared_preferences`) — no longer in the code
- New screens: Playlist (videos of the token's account, reloads as soon as the token is entered or changed), Live, Subtitles, Chapters, Custom Player, DRM
- Saved videos opens without a token: download by link always works, the account catalog appears once a token is set
- Removed the hard-coded API token from the example
- Example requires Dart 3.9 / Flutter 3.35, same as the plugin

### Docs

- `doc/android-native.md` rewritten for the native Android player; `doc/api.md` updated

## 0.2.5

Android player aligned with **kotlin-kinescope-player 0.1.20**

- Native dependency `io.kinescope:kotlin-kinescope-player:0.1.20`
- `PlayerParameters.drmAuthToken` — Authorization Backend token (Android options; iOS/Web `?drmauthtoken=` on the video URL)
- `PlayerParameters.showDefaultPoster` — opt out of the built-in default poster (Android)
- `PlayerParameters.referer` — HTTP Referer for **domain restrictions** (Android `setReferer` / options; default remains `https://kinescope.io/`)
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
