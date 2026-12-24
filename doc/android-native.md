# Android — native player

Native side of the SDK: [`kotlin-kinescope-player` **0.1.24**](https://github.com/kinescope/kotlin-kinescope-player) via hybrid-composition `PlatformView`.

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
implementation 'io.kinescope:kotlin-kinescope-shorts:0.1.24'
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

### Switching videos

```dart
controller.load(
  'nextVideoId',
  startPosition: const Duration(minutes: 2, seconds: 30), // optional
);
```

- `startPosition` — where playback starts. The player opens the video right there instead of loading the beginning and seeking, so switching (DRM videos too) is faster. Without it: from the start, or `PlayerParameters.t`. Ignored for live.
- `status` after `load`: `unknown` → `waiting` → **`ready`** → `playing` (with autoplay) or stays `ready`. `ready` comes once per `load`, also when the video starts playing right away — wait for it to hide your own loading overlay.
- **Keep one player and call `load`** for the next video (a playlist, next lesson). Do not rebuild `KinescopePlayer` with a new controller or a new `key` per video: that creates a new native player, waits for the video metadata, then creates a new view — a visible pause that depends on the network. With `load` the player and its view stay, only the new video is fetched, and the playback speed is kept.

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
| `showPoster` | `false` — no poster at all, black until the first frame (e.g. a playlist switched with `load`) |
| `watermark` | Watermark over the video — see [Watermark](#watermark) |
| `accentColor`, `show*Button`, `showSeekBar`, `showTime`, `controlsHideTimeout` | Chrome customization — see [UI customization](#ui-customization) |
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

A landscape video opens in fullscreen when the device is turned to landscape, and leaves it when turned back to portrait.

| `fullscreenOnRotate` | Rotate to fullscreen |
| --- | --- |
| not set (default) | Only while the fullscreen button is shown |
| `true` | Always, even with `showFullscreenButton: false` / `controls: false` |
| `false` | Never |

Turning back to portrait always leaves fullscreen. Portrait videos and PiP are ignored; the system auto-rotate lock is respected. The window rotates with a crossfade, and a portrait video fades in when it switches between the inline and the fullscreen view. Works for `KinescopeOfflinePlayer` too.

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

### Controls auto-hide

While the video plays, the controls (seek bar, time, buttons) hide on their own after the last touch; a tap shows them again.

```dart
parameters: const PlayerParameters(
  controlsHideTimeout: Duration(seconds: 2), // default 3 s
),
```

| Value | Behaviour |
| ----- | --------- |
| not set | Hide after 3 s |
| `Duration(seconds: n)` | Hide after `n` s |
| `Duration.zero` | Never hide on their own |

Before the first play and on pause the controls stay, so the Play button does not disappear. They also stay while Settings is open or the timeline is being dragged. Applies inline, in fullscreen and in `KinescopeOfflinePlayer`.

---

## Playback speed

```dart
controller.setPlaybackRate(1.5);                 // 1.0 normal, 0.5 half speed
final rate = await controller.getPlaybackRate(); // 1.5
```

- Any value above `0`; `<= 0` is ignored. Usual steps: `0.5`, `0.75`, `1.0`, `1.25`, `1.5`, `2.0`.
- The speed in the native Settings menu shows the same value, and a speed picked there is what `getPlaybackRate()` returns.
- Stays for the next videos loaded with `controller.load`, and in fullscreen, PiP and on Chromecast.
- Call it after the player is created (for example after the first `ready` status); earlier calls are dropped.
- `speedbtn: false` hides only the speed item in Settings; `setPlaybackRate` still works.

---

## Watermark

On Android there are two watermarks, and both are drawn the same way:

| Source | Who draws it | How to set it |
| ------ | ------------ | ------------- |
| Kinescope dashboard (player template, `sdk.watermark`) | kotlin-kinescope-player | In the dashboard, no code |
| `PlayerParameters.watermark` (`WatermarkParameters`) | The plugin, as an exact copy of the native drawing | In code, see below |

When both are set, both are shown. Use the one from code for per-user text (email, user id) that the dashboard cannot know.

### From code

```dart
parameters: const PlayerParameters(
  watermark: WatermarkParameters(
    text: 'user@example.com',
    mode: 'random', // or 'stripes'
    scale: 0.3,
    displayTimeout: WatermarkDisplayTimeout(visible: 5000, hidden: 2000),
    color: '#FFFFFF66',
  ),
),
```

| Field | Description | Default |
| ----- | ----------- | ------- |
| `text` | Watermark text. Empty or blank: no watermark | — |
| `mode` | `random`: the text jumps to a random place every 6 s. `stripes`: the text repeated in rows at −30° over the whole picture. Any other value: `random` | `random` |
| `scale` | Text width as a share of the picture width. Values above `1` are treated as `1`; `0`, negative or not set: default | `0.25` |
| `displayTimeout` | Blinking, ms. `WatermarkDisplayTimeout(visible: 5000, hidden: 2000)`: shown 5 s, hidden 2 s. `WatermarkDisplayTimeout.both(3000)`: shown and hidden 3 s each. Not set or `0`: always shown | always shown |
| `color` | CSS colour `#RGB`, `#RGBA`, `#RRGGBB` or `#RRGGBBAA` (alpha last, like CSS). Invalid value: default | white, 40 % |

### Examples

```dart
// Stripes over the whole picture, red at 50 %
WatermarkParameters(text: 'Confidential', mode: 'stripes', color: '#FF000080')

// Large text that blinks: 3 s on, 3 s off, new place each time
WatermarkParameters(
  text: 'user-42',
  scale: 0.5,
  displayTimeout: WatermarkDisplayTimeout.both(3000),
)
```

### Behaviour

- Same as the native watermark: the same defaults, bold font with a light shadow, font size limits (at least 10 sp, at most 15 % of the picture height), interval and stripe angle.
- With `displayTimeout` the text moves to a new place each time it appears; in `stripes` mode it blinks in place.
- Covers only the picture, not the letterbox bars, and follows pinch-to-zoom.
- Stays on in inline, fullscreen, Picture-in-Picture and `KinescopeOfflinePlayer`.
- Takes no touches: the controls under it keep working.
- Pass it before the first load, like other `PlayerParameters`.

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
await KinescopeSdkInfo.nativeSdkVersion();    // '0.1.24' on Android, null elsewhere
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

## Native UI (0.1.24)

Chrome is drawn by the native SDK, not a Flutter overlay.

| | |
| --- | --- |
| **Play / Pause** | 72 dp circle · play↔pause morph · replay at end |
| **Fullscreen** | Overlay · orientation follows video aspect (portrait stays portrait) |
| **Settings → Quality** | Names from `quality_map` (e.g. `480p`) |
| **PiP** | System PiP when the Activity opts in |
| **Captions** | Above the control bar · search in Settings → Subtitles |
| **Watermark** | Dashboard `sdk.watermark` + `WatermarkParameters`, both with text, `random` / `stripes`, scale, blinking, colour |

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
