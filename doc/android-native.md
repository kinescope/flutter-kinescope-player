# Android — native player

Native side of the SDK: [`kotlin-kinescope-player` **0.1.23**](https://github.com/kinescope/kotlin-kinescope-player) via hybrid-composition `PlatformView`.

← [Home](../README.md) · [iOS (native)](ios-native.md) · [Web (embed)](embed-webview.md) · [Shared API](api.md)

---

## Android features

| Feature | |
| ------- | --- |
| Native chrome (play/pause morph, settings, seek) | ✓ |
| Chrome customization: accent colour, per-element visibility | ✓ |
| Fullscreen: button, from code, on device rotation | ✓ |
| Content-aware orientation in fullscreen | ✓ |
| Picture-in-Picture | ✓ |
| Watermark: from the dashboard and from `WatermarkParameters` | ✓ |
| `preload: false` — metadata only until play | ✓ |
| Offline download (single quality) + Widevine DRM | ✓ |
| Quality labels from embed `quality_map` | ✓ |
| `setVolume()` | ✓ |
| Subtitles | native |

---

## Setup

### 1. API key (offline / DRM)

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await KinescopeOfflineDownload.instance.initialize(
    apiKey: 'your-kinescope-api-key',
  );
  runApp(const MyApp());
}
```

Same key as in the [native demo](https://github.com/kinescope/kotlin-kinescope-player).

### 2. Manifest

See [example AndroidManifest.xml](../example/android/app/src/main/AndroidManifest.xml).

| Setting | Why |
| ------- | --- |
| Download / notification permissions | Offline cache |
| `android:supportsPictureInPicture="true"` | System PiP |
| Broad `android:configChanges` | Avoid Activity recreate on FS / PiP / rotate |

The download service and its permissions come from the native library manifest — nothing to declare for them.

### 3. JDK 17

Builds need **JDK 17** (`flutter config --jdk-dir=…` or `org.gradle.java.home` in `gradle.properties`). JDK 25+ is not supported by the current AGP.

### 4. Shorts

Since 0.1.22 the native Shorts feed is a separate artifact (`kotlin-kinescope-shorts`). The plugin does not use it and does not add it. If your app uses Shorts directly, add it in your app module:

```groovy
implementation 'io.kinescope:kotlin-kinescope-shorts:0.1.23'
```

---

## Example app

`example/` follows the native demo app (kotlin-kinescope-player `app`): header, **API token card** (the token is entered in the app and stored on the device, not in the code), screens grouped into sections, plugin and native SDK versions at the bottom.

| Section | Screen | What it shows |
| ------- | ------ | ------------- |
| Playback | Playlist · API | Videos of the token's account, first one autoplays; reloads when the token changes |
| Playback | Player | Control from Flutter: play, pause, seek, volume, fullscreen |
| Playback | Live | Live by ID, protected live, errors |
| Player features | Subtitles | Subtitle tracks and styling |
| Player features | Chapters | Chapter markers on the timeline |
| Player features | Custom Player | `PlayerParameters` toggles: controls, preload, fullscreen on rotate, accent colour, watermark |
| Protected content | DRM | Widevine-protected VOD |
| Protected content | Saved videos | Offline downloads by link, including DRM; account catalog with a token |

```bash
cd example
flutter run
```

---

## Online playback

```dart
KinescopePlayer(
  controller: KinescopePlayerController(
    'yourVideoId',
    parameters: const PlayerParameters(
      autoplay: true,
      muted: true,
      loop: true,
      texttrack: true,
    ),
  ),
  aspectRatio: 16 / 9,
)
```

On Android the widget uses hybrid composition and a pop guard: **Back** exits fullscreen / hides the surface first, then pops the route — no leftover video frame.

---

## PlayerParameters on Android

| Parameter | Android behaviour |
| --------- | ----------------- |
| `autoplay`, `muted`, `loop`, `playsinline` | Native player options |
| `controls` | `false` hides the whole chrome: Play / Pause, timeline, time, options, fullscreen, chapters |
| `texttrack` | Turn subtitles on at load; also shows the CC button unless `showSubtitlesButton` is set |
| `t` | Start position in seconds, applied on every load. Ignored for live |
| `preload` | `false` — only metadata (duration, poster) is loaded until the first play. Ignored with `autoplay` |
| `background` | Autoplay + muted + loop + no controls |
| `header` | Video title / author over the player |
| `transparent` | Transparent background instead of black |
| `autofocus` | Request focus once loaded (TV / D-pad, keyboards) |
| `autopause` | Pause this player when another one starts |
| `speedbtn` | `false` hides playback speed in Settings |
| `disableFiles` | `true` hides attachments |
| `dnt` | No analytics events |
| `externalId` | Viewer id in analytics (`Session.ExternalID`) |
| `baseUrl` | Base URL for `{videoId}.json` metadata (custom player domain) |
| `userAgent` | `User-Agent` for video, subtitle and metadata requests |
| `drmAuthToken` | Authorization Backend token for DRM |
| `referer` | HTTP `Referer` for domain restrictions |
| `showDefaultPoster` | `false` — no built-in poster when the video has none |
| `watermark` | Watermark over the video — see [Watermark](#watermark) |
| `accentColor`, `show*Button`, `showSeekBar`, `showTime` | Chrome customization — see [UI customization](#ui-customization) |
| `fullscreenOnRotate` | Fullscreen on device rotation — see [Fullscreen](#fullscreen) |
| `onEnterFullScreen`, `onExitFullScreen`, `onEnterPictureInPicture`, `onExitPictureInPicture` | Callbacks |

Pass values before the first load: they go into native options when the player is created. Full cross-platform table: [api.md](api.md).

---

## Fullscreen

### From code

```dart
controller.enterFullscreen(); // works with controls: false and a hidden button
controller.exitFullscreen();
final inFullscreen = controller.isFullscreen;
```

`onEnterFullScreen` / `onExitFullScreen` fire the same way as for the button. Back leaves fullscreen first.

### On rotation

```dart
parameters: const PlayerParameters(
  fullscreenOnRotate: true, // landscape video + device turned to landscape → fullscreen
),
```

Off by default. Turning back to portrait leaves fullscreen. Portrait videos and PiP are ignored; the system auto-rotate lock is respected. Works for `KinescopeOfflinePlayer` too.

In fullscreen the orientation follows the video: portrait videos stay portrait.

---

## UI customization

```dart
parameters: const PlayerParameters(
  accentColor: Color(0xFFFF5722),  // played part of the timeline + scrubber
  showChaptersButton: false,
  showFullscreenButton: false,      // enterFullscreen() still works
  speedbtn: false,                  // hide playback speed in Settings
),
```

| Flag | Element |
| ---- | ------- |
| `showPlayPauseButton` | Center Play / Pause |
| `showSeekBar` | Timeline |
| `showTime` | Current time / duration |
| `showOptionsButton` | Options (⋯ / settings) |
| `showFullscreenButton` | Fullscreen button |
| `showChaptersButton` | Chapters (when the video has chapters) |
| `showSubtitlesButton` | CC button (when the video has subtitles) |

`null` keeps the default derived from `controls`. `controls: false` still hides the whole chrome — the flags only hide single elements while controls are on. In the narrow inline layout the native player always shows time while controls are on; `showTime` applies to the wide and fullscreen layouts.

---

## Watermark

```dart
parameters: const PlayerParameters(
  watermark: WatermarkParameters(
    text: 'user@example.com',
    mode: 'random', // or 'stripes'
  ),
),
```

| `mode` | |
| ------ | --- |
| `random` (default) | Text jumps to a random place every 6 s |
| `stripes` | Text repeated in diagonal rows over the whole picture |

The watermark covers only the picture (not the letterbox bars), follows pinch-to-zoom and stays on in fullscreen, PiP and `KinescopeOfflinePlayer`. White, 40 % opacity, about a quarter of the video width.

A watermark configured in the Kinescope dashboard (`sdk.watermark`) is drawn by the native player on its own — no code needed. When both are set, both are shown.

---

## Preload

```dart
parameters: const PlayerParameters(
  preload: false,
),
```

With `preload: false` the player loads only the manifest: duration, poster and the Play button are ready, video and audio are not downloaded. Download starts on the first play — the native Play button or `controller.play()`. Ignored with `autoplay: true` / `background: true`. Not applied to `KinescopeOfflinePlayer` (local files).

---

## Live

```dart
KinescopePlayer(
  controller: KinescopePlayerController(
    'yourLiveId',
    parameters: const PlayerParameters(autoplay: true),
  ),
)
```

The native player detects a broadcast from the metadata and shows the live badge and the start-time informer before the broadcast. The awaiting cover is off by default (it flashed before the first frame); turn it on with `showLiveAwaitingCover: true` — it is then shown only before a scheduled broadcast. `t` (start position) is ignored for live.

**Protected live (Widevine over HLS)** plays since native 0.1.23 and needs **Android 7.1 (API 25)** or newer. It goes through the secure decoder, which draws only into a `SurfaceView`: the plugin recreates the inline view (and the PiP view) with a `SurfaceView` for such videos, other videos keep the `TextureView`. Playback is not interrupted. On Android 7.0 the load fails with `KinescopePlayerError.drmNotSupported` — see [Errors](#errors). Live broadcasts with `free` protection (ClearKey / `SAMPLE-AES`) are not supported by Media3.

## Errors

```dart
controller.errors.listen((error) {
  switch (error.code) {
    case KinescopePlayerError.drmNotSupported:
      // Protected HLS needs Android 7.1+
      break;
    case KinescopePlayerError.loadFailed:
      // Network, wrong id, domain restrictions, …
      break;
  }
});
```

| Code | When |
| ---- | ---- |
| `LOAD_FAILED` | Video metadata could not be loaded |
| `DRM_NOT_SUPPORTED` | Protected HLS (live DRM) on Android below 7.1 |

## Versions

```dart
KinescopeSdkInfo.pluginVersion;               // '0.2.7'
await KinescopeSdkInfo.nativeSdkVersion();    // '0.1.23' on Android, null elsewhere
```

## DRM Authorization Backend

```dart
parameters: const PlayerParameters(
  drmAuthToken: 'your-jwt-or-token',
  // showDefaultPoster: false, // optional: hide built-in poster fallback
),
```

Set `drmAuthToken` before the first load (it is passed into native options at player create).

## Domain restrictions

If the video is limited to specific domains in the Kinescope dashboard, set a matching `Referer` **before** `loadVideo`. The native SDK default is `https://kinescope.io/`. This does **not** open embedding on other sites — it only makes the app’s metadata / DRM requests match the allow list.

```dart
parameters: const PlayerParameters(
  referer: 'https://your-domain.com/',
  // often combined with Authorization Backend:
  // drmAuthToken: 'your-jwt-or-token',
),
```

See also native docs: [player-options.md](https://github.com/kinescope/kotlin-kinescope-player/blob/main/docs/player-options.md).

---

## Native UI (0.1.23)

Chrome is drawn by the native SDK, not a Flutter overlay.

| | |
| --- | --- |
| **Play / Pause** | 72 dp circle · play↔pause morph · replay at end |
| **Fullscreen** | Overlay · orientation follows video aspect (portrait stays portrait) |
| **Settings → Quality** | Names from `quality_map` (e.g. `480p`) |
| **PiP** | System PiP when the Activity opts in |
| **Captions** | Above the control bar · search in Settings → Subtitles |
| **Watermark** | Dashboard `sdk.watermark` (text, `random` / `stripes`, blinking, colour) + `WatermarkParameters` |

---

## Offline download & playback

Caches **one** chosen HLS/DASH height (not the full ladder).

```dart
final downloads = KinescopeOfflineDownload.instance;

// By video id (catalog / API)
final qualities = await downloads.listDownloadQualities('yourVideoId');
final chosen = qualities.first; // or show a picker

final info = await downloads.downloadVideo(
  'yourVideoId',
  videoHeightPx: chosen.height,
  qualityHint: chosen.label,
);

// Or by link: video id, kinescope.io URL, or direct .m3u8 / .mpd
final fromUrl = await downloads.downloadFromUrl(
  'https://kinescope.io/yourVideoId',
  // 'https://cdn.example/master.m3u8',
  videoHeightPx: chosen.height,
  qualityHint: chosen.label,
);

downloads.updates.listen((u) {
  final d = u.download;
  // d.percent, d.state, d.progressLabel, d.qualityLabel, …
});

KinescopeOfflinePlayer(contentId: info.contentId);
```

Omit `videoHeightPx` to download the highest available quality.

| API | |
| --- | --- |
| `listDownloadQualities` / `downloadVideo` | By Kinescope video id |
| `listDownloadQualitiesFromUrl` / `downloadFromUrl` | By id, page URL, or HLS/DASH manifest |
| `getVideoCatalog()` | Project catalog (`id`, `title`, `durationSeconds`, `subtitle`, `posterUrl`) |
| `setApiKey(token)` | Replace or clear (`null` / empty) the API token at runtime |
| `getCompletedDownloads()` / `getAllDownloads()` | Local cache |
| `removeDownload(contentId)` | Delete |

`KinescopeOfflinePlayer` uses the same native chrome as online (FS, PiP, settings), the same `PlayerParameters` (customization, watermark, `fullscreenOnRotate`) and the same Back / pop guard. Fullscreen from code is available for `KinescopePlayer` only.

Downloads and offline DRM licenses made with earlier plugin versions keep working after the update to native 0.1.22+.

Quality bottom-sheet example: [example app](../example/lib/pages/offline_add_download_page.dart).
