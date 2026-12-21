# Example app

`example/` shows every feature of the plugin on Android and iOS.

← [Home](../README.md) · [Getting started](getting-started.md) · [Android](android-native.md) · [iOS](ios-native.md) · [Shared API](api.md)

---

## Run

```bash
cd example
flutter run
```

## Home screen

The home screen is the stand layout of the native demo apps: an **API token** card on top, demo screens in sections, versions of the plugin and the native player at the bottom.

| Section | Screens |
| --- | --- |
| Playback | Playlist (API), Player (playback from Flutter: play, seek, volume, fullscreen), Live (stream by id, including DRM) |
| Player features | Subtitles, Chapters, Speed & controls (iOS: `setPlaybackRate()` with the measured speed, `controlsHideTimeout`), Custom Player (`PlayerParameters`: colors, controls, watermark, preload) |
| Protected content | DRM (Widevine on Android, FairPlay on an iOS device), Saved videos (offline downloads, including DRM; download by link works without a token, the account catalog needs one) |

## API token

The API token is entered on the device (token card) and kept there; a blank value clears it, also in the plugin. Screens marked **API** ask for it on first open. Playlist and the catalog in Saved videos reload as soon as the token changes.

Platform details → [Android example app](android-native.md#example-app).
