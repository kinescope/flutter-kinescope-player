# Shared API

Types shared by **native (Android, iOS)** and **embed (Web)**.

← [Home](../README.md) · [Android](android-native.md) · [iOS](ios-native.md) · [Web](embed-webview.md)

---

## KinescopePlayer

```dart
KinescopePlayer(
  controller: controller,
  aspectRatio: 16 / 9,
)
```

Same widget on every platform: native player on Android and iOS, embed on Web.

---

## KinescopePlayerController

Controls playback and exposes status / time streams.

```dart
final controller = KinescopePlayerController(
  'yourVideoId',
  parameters: const PlayerParameters(autoplay: true),
);

controller.status.listen((status) {
  // KinescopePlayerStatus: init, ready, playing, waiting, pause, ended, unknown
});

controller.timeUpdateStream.listen((update) {
  // current position & percent
});
```

### Available methods

| Method | Description | Android | iOS | Web |
| ------ | ----------- | :---: | :---: | :---: |
| `play()` | Plays the currently cued / loaded video. | ✓ | ✓ | ✓ |
| `pause()` | Pauses the currently playing video. | ✓ | ✓ | ✓ |
| `stop()` | Stops and cancels loading of the current video. | ✓ | ✓ | ✓ |
| `load(String videoId, {Duration? startPosition})` | Loads the specified video. Playback follows `autoplay`. `startPosition`: where playback starts, without loading the beginning first (`null`: from the start or `t`). Android: `status` gets `ready` once per load, also when the video starts playing right away. | ✓ | ✓ (no `startPosition`) | ✓ (no `startPosition`) |
| `getCurrentTime()` | Returns current position (`Future<Duration>`). | ✓ | ✓ | ✓ |
| `getDuration()` | Returns duration of the video (`Future<Duration>`). | ✓ | ✓ | ✓ |
| `seekTo(Duration position)` | Seeks to a specified time in the video. | ✓ | ✓ | ✓ |
| `setPlaybackRate(double rate)` | Playback speed: `1.0` normal, `1.5` faster, `0.5` slower. Stays for the next videos loaded with `load`. | ✓ | ✓ | — |
| `getPlaybackRate()` | Current playback speed (`Future<double>`). `1.0` where not supported. | ✓ | ✓ | — |
| `mute()` | Mutes the player. | ✓ | ✓ | ✓ |
| `unmute()` | Unmutes the player. | ✓ | ✓ | ✓ |
| `setVolume(double volume)` | Sets volume `0.0`–`1.0`. | ✓ | ✓ | ✓ |
| `enterFullscreen()` | Opens fullscreen from code. Works with `controls: false` / hidden fullscreen button. Fires `onEnterFullScreen`. | ✓ | ✓ | — |
| `exitFullscreen()` | Closes fullscreen from code. Fires `onExitFullScreen`. | ✓ | ✓ | — |
| `isFullscreen` | Whether the player is in fullscreen. | ✓ | ✓ | — |
| `reloadSubtitles()` | Loads the subtitle list again without restarting the video; returns track titles (`Future<List<String>>`). Empty list where not supported. | — | ✓ | — |
| `getQualities()` | Qualities of the current video: `auto`, renditions (`1080p`, `720p`…), `audio` when the stream has one (`Future<List<String>>`). Empty until the video loads. | — | ✓ | — |
| `getQuality()` | Quality in use, in the terms of `getQualities()` (`Future<String?>`). | — | ✓ | — |
| `setQuality(String name)` | `auto`, a height (`720` or `720p`) or `audio`. Unknown names fall back to `auto`. | — | ✓ | — |
| `getAudioTracks()` | Audio track titles (`Future<List<String>>`); empty with a single track. | — | ✓ | — |
| `setAudioTrack(int index)` | Selects an audio track by its index in `getAudioTracks()`. | — | ✓ | — |
| `getSubtitles()` | Subtitle track titles as the settings menu shows them (`Future<List<String>>`). | — | ✓ | — |
| `getSelectedSubtitle()` | Title of the track that is on, `null` while subtitles are off (`Future<String?>`). | — | ✓ | — |
| `enableSubtitles([String? track])` | Turns subtitles on: a title from `getSubtitles()` or a language code (`en`); `null` selects the first track. Can be called before the video loads. | — | ✓ | — |
| `disableSubtitles()` | Turns subtitles off. | — | ✓ | — |
| `errors` | Stream of `KinescopePlayerError` (`LOAD_FAILED`, `DRM_NOT_SUPPORTED`). | ✓ | — | — |
| `dispose()` | Closes status, time-update and error streams. | ✓ | ✓ | ✓ |

`KinescopeWarmup.start()` (iOS): one-time native start-up work before the first player, see [ios-native.md](ios-native.md#first-open-after-install).

---

## PlayerParameters

Initial options for `KinescopePlayerController`.

Android and iOS pass a native subset into the player. Web maps parameters onto the Kinescope iframe. `—` means that platform ignores the value.

On Android and iOS, an unset bool uses the default in the table. On Web, an unset value is omitted and the embed keeps its own default.

### All parameters

| Parameter | What it does | Default | Android | iOS | Web |
| --------- | ------------ | ------- | :---: | :---: | :---: |
| `autoplay` | Start playback after the video is ready. On iOS the player starts, then pauses when this is `false`. | `false` | ✓ | ✓ | ✓ |
| `muted` | Start muted. | `false` | ✓ | ✓ | ✓ |
| `loop` | Replay from the start when playback ends. | `false` | ✓ | ✓ | ✓ |
| `playsinline` | Stay inline. On iOS, `false` opens native fullscreen after the video loads. | `true` | ✓ | ✓ | ✓ |
| `texttrack` | Turn subtitles on at load when the video has them. iOS: `false` turns subtitles off. | unset | ✓ | ✓ | ✓ |
| `controls` | Show controls. `false` hides the whole native chrome (play/pause, seek bar, time, option buttons). | `true` | ✓ | ✓ | ✓ |
| `drmAuthToken` | Authorization Backend token (`drmauthtoken`) for DRM-protected videos. | — | ✓ | ✓ | ✓ |
| `showDefaultPoster` | Built-in default poster when metadata has no poster URL. | `true` | ✓ | ✓ | — |
| `showPoster` | `false` — no poster at all (neither the video poster nor the default one): black until the first frame, also after `load`. | `true` (Android), `false` (iOS) | ✓ | ✓ | — |
| `accentColor` | Accent colour (`Color`): played part of the timeline and scrubber; on iOS also the play button. | Kinescope brand | ✓ | ✓ | — |
| `showPlayPauseButton` | Show Play / Pause. `null` follows `controls`. | — | ✓ | ✓ | — |
| `showSeekBar` | Show the timeline. `null` follows `controls`. | — | ✓ | ✓ | — |
| `showTime` | Show current time / duration. Android: narrow inline layout always shows time while controls are on. | — | ✓ | ✓ | — |
| `showOptionsButton` | Show the options / settings button. | — | ✓ | ✓ | — |
| `showFullscreenButton` | Show the fullscreen button. `enterFullscreen()` still works when hidden. | — | ✓ | ✓ | — |
| `showChaptersButton` | Show the chapters button (when the video has chapters). | — | ✓ | ✓ | — |
| `showSubtitlesButton` | Show the subtitles (CC) button. Android: by default shown only with `texttrack: true`. | — | ✓ | ✓ | — |
| `controlsHideTimeout` | How long the controls (seek bar, time, buttons) stay on screen after the last touch while the video plays. `Duration.zero`: never hide on their own. Before the first play and on pause they stay. | 3 s | ✓ | ✓ | — |
| `showLiveAwaitingCover` | Live: built-in cover before a scheduled broadcast starts. iOS always shows it. | `false` | ✓ | — | — |
| `fullscreenOnRotate` | Fullscreen when a landscape video is turned to landscape; back to portrait leaves it. `null` — only while the fullscreen button is shown, `true` — always, `false` — never. Respects the auto-rotate lock. | `null` (follows the button) | ✓ | ✓ | — |
| `referer` | HTTP `Referer` when the video has **domain restrictions** in the dashboard. Must match an allow-listed domain. Does not open embedding on other sites. | `https://kinescope.io/` | ✓ | ✓ | — |
| `autofocus` | Set focus to the player. Android: request focus once loaded (TV / D-pad). iOS: hardware keyboard (space, arrows). | embed | ✓ | ✓ | ✓ |
| `autopause` | Pause this player when another one with `autopause` starts playing. | — | ✓ | ✓ | ✓ |
| `preload` | Preload. Android: `false` loads only metadata until the first play (ignored with `autoplay`). iOS: `true` buffers ahead, `false` keeps a short buffer. | embed | ✓ | ✓ | ✓ |
| `userAgent` | Overrides the User-Agent. iOS: `KinescopeConfig(userAgent:)`, global for all players. | — | ✓ | ✓ | ✓ |
| `externalId` | Any string that represents a user on an external system (analytics). | `''` | ✓ | ✓ | ✓ |
| `baseUrl` | Custom host. Android: base URL for `{videoId}.json` metadata. iOS: `KinescopeConfig(endpoint:)`, global for all players. | — | ✓ | ✓ | ✓ |
| `dnt` | Disable sent analytics. | — | ✓ | ✓ | ✓ |
| `background` | Background video: autoplay, muted, loop, no controls. | — | ✓ | ✓ | ✓ |
| `t` | Seek to this time (seconds) on load. Ignored for live. | — | ✓ | ✓ | ✓ |
| `transparent` | Transparent background. | — | ✓ | ✓ | ✓ |
| `speedbtn` | Visibility of the playback speed choice. Android and iOS: the speed row in Settings. | — | ✓ | ✓ | ✓ |
| `header` | Visibility of the header (title / author). | — | ✓ | ✓ | ✓ |
| `disableFiles` | Hide additional materials. | — | ✓ | ✓ | ✓ |
| `watermark` | Your own watermark over the video via [`WatermarkParameters`](#watermarkparameters). A watermark set in the Kinescope dashboard is shown on its own, no code needed. | empty | ✓ + server | server | ✓ |
| `allowsBackgroundPlayback` | Keep the sound playing in the background. Needs `audio` in `UIBackgroundModes`. | `false` | — | ✓ | — |
| `nowPlaying` | Lock Screen and Control Center controls. One player at a time. Needs `audio` in `UIBackgroundModes`. | `false` | — | ✓ | — |
| `keepScreenOn` | Keep the screen on while the player is on screen, also paused, buffering or before a live broadcast starts. Android keeps the screen on while playing by itself. | `false` | — | ✓ | — |
| `showPosterOnVideoChange` | On `load()` of the next video: `true` shows its poster while it loads, `false` keeps black until the first frame. | `false` | — | ✓ | — |
| `animateFullscreen` | Fullscreen grows from the player's place and shrinks back, turning a landscape video. `false` switches at once. | `true` | — | ✓ | — |
| `optionsCollapseTimeout` | How long the buttons behind "…" stay open without a tap. `Duration.zero` keeps them open. | 5 s | — | ✓ | — |
| `keyboardShortcuts` | Hardware keyboard: space plays or pauses, arrows seek 10 s. | `true` | — | ✓ | — |
| `maxVideoHeight` | Preferred top quality as a picture height (`720`). Automatic quality stays at or below it; a video with only larger renditions still plays. | no limit | — | ✓ | — |
| `onCaptionSearchOpened` / `onCaptionSearchClosed` | Caption search opened / closed over the player (hide your own buttons over the video). | — | — | ✓ | — |
| `defaultPosterAsset` | Flutter asset in place of the built-in poster. | — | — | ✓ | — |
| `liveAwaitingCoverAsset` | Flutter asset shown before a live broadcast starts. | — | — | ✓ | — |
| `onEnterFullScreen` | Callback when entering fullscreen. | — | ✓ | ✓ | ✓ |
| `onExitFullScreen` | Callback when exiting fullscreen. | — | ✓ | ✓ | ✓ |
| `onEnterPictureInPicture` | Callback when entering PiP. iOS PiP is the system button and does not call this. | — | ✓ | — | — |
| `onExitPictureInPicture` | Callback when exiting PiP. iOS does not call this. | — | ✓ | — | — |

### Example

```dart
const PlayerParameters(
  autoplay: true,
  muted: true,
  loop: true,
  playsinline: true,
  texttrack: true,
  controls: true,
  header: true,
  speedbtn: true,
  drmAuthToken: 'your-auth-backend-token',
  showDefaultPoster: true,
  referer: 'https://your-domain.com/',
  externalId: 'user-123',
  watermark: WatermarkParameters(
    mode: 'random',
    text: 'Confidential',
  ),
  onEnterFullScreen: null, // or your callback
  onExitFullScreen: null,
);
```

### WatermarkParameters

The same fields as the watermark of a Kinescope player template (`sdk.watermark` in the video metadata).

| Field | Description | Default | Android | iOS | Web |
| ----- | ----------- | ------- | :---: | :---: | :---: |
| `text` | Watermark text. Empty or blank: no watermark. | — | ✓ | server | ✓ |
| `mode` | `random` moves the text around the frame every 6 seconds; `stripes` draws diagonal rows over the whole frame. | `random` | ✓ | server | ✓ |
| `scale` | Text width as a share of the frame width. | `0.25` | ✓ | server | ✓ |
| `displayTimeout` | Blinking, ms: `WatermarkDisplayTimeout(visible:, hidden:)` or `WatermarkDisplayTimeout.both(ms)` (same show and hide time). | always shown | ✓ | server | ✓ |
| `color` | CSS colour `#RGB`, `#RGBA`, `#RRGGBB` or `#RRGGBBAA`. | white, 40% | ✓ | server | ✓ |

**server** — on iOS, KinescopeSDK draws the watermark configured in Kinescope, with all these fields (`text`, `mode`, `scale`, `display_timeout`, `color`), including fullscreen, pinch zoom and offline. Values from Flutter are not used on iOS: KinescopeSDK has no API to set a watermark from code.

On Android the dashboard watermark is drawn by kotlin-kinescope-player as well; a watermark from `WatermarkParameters` is drawn by the plugin on top of it with all these fields, the same way as the native player draws the dashboard one.

```dart
const WatermarkParameters(
  text: 'Confidential',
  mode: 'stripes',
  scale: 0.3,
  displayTimeout: WatermarkDisplayTimeout(visible: 5000, hidden: 2000),
  color: '#FFFFFF66',
);
```

---

## Platform notes

| | |
| --- | --- |
| **Android native** | Setup, PiP, offline, chrome → [android-native.md](android-native.md) |
| **iOS native** | KinescopeSDK 1.0.8, fullscreen, PiP, offline → [ios-native.md](ios-native.md) |
| **Web embed** | iframe specifics → [embed-webview.md](embed-webview.md) |
