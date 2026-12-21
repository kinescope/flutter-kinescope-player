import AVFoundation
import KinescopeSDK
import UIKit

struct KinescopeIosPlayerOptions {
    let autoplay: Bool
    let muted: Bool
    let loop: Bool
    let controls: Bool
    let playsinline: Bool
    let drmAuthToken: String?
    let referer: String?
    // KinescopeSDK 1.0.4: web embed parameters.
    let startTime: TimeInterval?
    let doNotTrack: Bool
    let autopause: Bool
    let background: Bool
    let autofocus: Bool
    let externalId: String?
    /// `nil` keeps the SDK default (subtitles off until the viewer turns them on).
    let texttrack: Bool?
    let showsHeader: Bool
    let showsDefaultPoster: Bool
    let transparentBackground: Bool
    let endpoint: String?
    let userAgent: String?
    let allowsBackgroundPlayback: Bool
    /// `nil` keeps the SDK default: rotation follows the fullscreen button.
    let fullscreenOnRotate: Bool?
    let nowPlayingEnabled: Bool
    /// `none`, `metadata` or `auto` for `setPreload(_:)`. `nil` keeps the SDK default.
    let preload: String?
    let showsPlayPauseButton: Bool
    let showsTimeline: Bool
    let showsTimeIndicator: Bool
    let defaultPoster: UIImage?
    let liveAwaitingCover: UIImage?
    /// Seek bar and play button color.
    let accentColor: UIColor?
    let showsOptionsButton: Bool
    let showsFullscreenButton: Bool
    let showsChaptersButton: Bool
    let showsSubtitlesButton: Bool
    /// `disableFiles`: hides additional materials.
    let hidesAttachments: Bool
    /// Keep the screen on while the player is on screen, playing or not.
    let keepScreenOn: Bool
    // KinescopeSDK 1.0.7
    /// `false`: no poster at all, the view stays black until the picture. `nil`: SDK default (`true`).
    let showsPoster: Bool?
    /// `true`: the next video's poster while it loads. `nil`: SDK default (black until the first frame).
    let showsPosterOnVideoChange: Bool?
    /// `false`: fullscreen switches without animation. `nil`: SDK default (animated).
    let animatesFullscreen: Bool?
    /// Fold-back delay of the buttons behind "…". `.keepOpen`: never fold back. `nil`: SDK default (5 s).
    let optionsCollapseTimeout: OptionsCollapse?
    /// How long the controls stay on screen during playback. `.keepOpen`: never hidden on their own.
    /// `nil`: SDK default (3 s).
    let controlsHideTimeout: OptionsCollapse?
    /// Space and arrows on a hardware keyboard. `nil`: SDK default (on).
    let keyboardShortcuts: Bool?
    /// `speedbtn`: `false` hides the speed row in the settings menu. `nil`: SDK default (shown).
    let showsPlaybackRateSetting: Bool?
    /// Preferred top rendition height, for `setMaximumVideoHeight(_:)`. `nil`: no limit.
    let maxVideoHeight: CGFloat?

    enum OptionsCollapse {
        case after(TimeInterval)
        case keepOpen
    }

    init(args: [String: Any]?) {
        autoplay = args?["autoplay"] as? Bool ?? false
        muted = args?["muted"] as? Bool ?? false
        loop = args?["loop"] as? Bool ?? false
        controls = args?["controls"] as? Bool ?? true
        playsinline = args?["playsinline"] as? Bool ?? true
        let token = (args?["drmAuthToken"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        drmAuthToken = (token?.isEmpty == false) ? token : nil
        let refererValue = (args?["referer"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        referer = (refererValue?.isEmpty == false) ? refererValue : nil
        if let seconds = (args?["t"] as? NSNumber)?.doubleValue, seconds > 0 {
            startTime = seconds
        } else {
            startTime = nil
        }
        doNotTrack = args?["dnt"] as? Bool ?? false
        autopause = args?["autopause"] as? Bool ?? false
        background = args?["background"] as? Bool ?? false
        autofocus = args?["autofocus"] as? Bool ?? false
        externalId = kinescopeNonEmpty(args?["externalId"])
        texttrack = args?["texttrack"] as? Bool
        showsHeader = args?["header"] as? Bool ?? true
        showsDefaultPoster = args?["showDefaultPoster"] as? Bool ?? true
        transparentBackground = args?["transparent"] as? Bool ?? false
        endpoint = kinescopeNonEmpty(args?["baseUrl"])
        userAgent = kinescopeNonEmpty(args?["userAgent"])
        allowsBackgroundPlayback = args?["allowsBackgroundPlayback"] as? Bool ?? false
        fullscreenOnRotate = args?["fullscreenOnRotate"] as? Bool
        nowPlayingEnabled = args?["nowPlaying"] as? Bool ?? false
        switch args?["preload"] as? Bool {
        case true?:
            preload = "auto"
        case false?:
            preload = "none"
        case nil:
            preload = nil
        }
        showsPlayPauseButton = args?["showPlayPauseButton"] as? Bool ?? true
        showsTimeline = args?["showTimeline"] as? Bool ?? true
        showsTimeIndicator = args?["showTimeIndicator"] as? Bool ?? true
        defaultPoster = kinescopeFlutterImage(args?["defaultPosterAsset"])
        liveAwaitingCover = kinescopeFlutterImage(args?["liveAwaitingCoverAsset"])
        accentColor = kinescopeColor(args?["accentColor"])
        showsOptionsButton = args?["showOptionsButton"] as? Bool ?? true
        showsFullscreenButton = args?["showFullscreenButton"] as? Bool ?? true
        showsChaptersButton = args?["showChaptersButton"] as? Bool ?? true
        showsSubtitlesButton = args?["showSubtitlesButton"] as? Bool ?? true
        hidesAttachments = args?["disableFiles"] as? Bool ?? false
        keepScreenOn = args?["keepScreenOn"] as? Bool ?? false
        showsPoster = args?["showPoster"] as? Bool
        showsPosterOnVideoChange = args?["showPosterOnVideoChange"] as? Bool
        animatesFullscreen = args?["animateFullscreen"] as? Bool
        if let ms = (args?["optionsCollapseTimeoutMs"] as? NSNumber)?.intValue {
            optionsCollapseTimeout = ms > 0 ? .after(TimeInterval(ms) / 1000) : .keepOpen
        } else {
            optionsCollapseTimeout = nil
        }
        if let ms = (args?["controlsHideTimeoutMs"] as? NSNumber)?.intValue {
            controlsHideTimeout = ms > 0 ? .after(TimeInterval(ms) / 1000) : .keepOpen
        } else {
            controlsHideTimeout = nil
        }
        keyboardShortcuts = args?["keyboardShortcuts"] as? Bool
        showsPlaybackRateSetting = args?["speedbtn"] as? Bool
        if let height = (args?["maxVideoHeight"] as? NSNumber)?.doubleValue, height > 0 {
            maxVideoHeight = CGFloat(height)
        } else {
            maxVideoHeight = nil
        }
    }

    /// Buttons hidden with `disableOptions(_:)`.
    var disabledPlayerOptions: [KinescopePlayerOption] {
        guard controls else {
            return [.more, .fullscreen, .settings, .attachments, .download, .airPlay, .subtitles, .pip, .chapters]
        }
        var disabled: [KinescopePlayerOption] = []
        if !showsOptionsButton {
            disabled += [.more, .settings]
        }
        if !showsFullscreenButton {
            disabled.append(.fullscreen)
        }
        if !showsChaptersButton {
            disabled.append(.chapters)
        }
        if !showsSubtitlesButton {
            disabled.append(.subtitles)
        }
        if hidesAttachments {
            disabled.append(.attachments)
        }
        return disabled
    }

    /// Layout of the `KinescopePlayerView` for these options.
    var viewConfiguration: KinescopePlayerViewConfiguration {
        var builder = KinescopePlayerViewConfiguration.builder()
            .setShowsDefaultPoster(showsDefaultPoster)
            .setTransparentBackground(transparentBackground)
            .setDefaultPoster(defaultPoster)
            .setLiveAwaitingCover(liveAwaitingCover)
        if let fullscreenOnRotate {
            builder = builder.setFullscreenOnRotate(fullscreenOnRotate)
        }
        if let showsPoster {
            builder = builder.setShowsPoster(showsPoster)
        }
        if let showsPosterOnVideoChange {
            builder = builder.setShowsPosterOnVideoChange(showsPosterOnVideoChange)
        }
        if let animatesFullscreen {
            builder = builder.setAnimatesFullscreen(animatesFullscreen)
        }
        guard controls else {
            // Same as Android: no play/pause, seek bar, time or option buttons.
            // The player is still driven from KinescopePlayerController.
            return builder
                .setOverlay(nil)
                .setControlPanel(nil)
                .build()
        }
        if !showsHeader || !showsPlayPauseButton || accentColor != nil {
            var overlay = KinescopePlayerOverlayConfiguration.builder()
                .setShowsHeader(showsHeader)
                .setShowsPlayPauseButton(showsPlayPauseButton)
            if let accentColor {
                overlay = overlay.setPlayBackgroundColor(accentColor)
            }
            builder = builder.setOverlay(overlay.build())
        }
        if !showsTimeline || !showsTimeIndicator || accentColor != nil || optionsCollapseTimeout != nil
            || controlsHideTimeout != nil {
            var panel = KinescopeControlPanelConfiguration.builder()
                .setShowsTimeline(showsTimeline)
                .setShowsTimeIndicator(showsTimeIndicator)
            switch controlsHideTimeout {
            case .after(let seconds)?:
                panel = panel.setHideOnPlayTimeout(seconds)
            case .keepOpen?:
                panel = panel.setHideOnPlayTimeout(nil)
            case nil:
                break
            }
            switch optionsCollapseTimeout {
            case .after(let seconds)?:
                panel = panel.setOptionsCollapseTimeout(seconds)
            case .keepOpen?:
                panel = panel.setOptionsCollapseTimeout(nil)
            case nil:
                break
            }
            if let accentColor {
                panel = panel.setTimeline(
                    KinescopePlayerTimelineConfiguration.builder()
                        .setActiveColor(accentColor)
                        .build()
                )
            }
            builder = builder.setControlPanel(panel.build())
        }
        return builder.build()
    }
}

/// Resolves Flutter asset keys (`assets/poster.png`) to files in the app bundle.
/// Set by the plugin on registration.
var kinescopeFlutterAssetKey: ((String) -> String)?

/// Image from a Flutter asset declared in the app `pubspec.yaml`.
func kinescopeFlutterImage(_ raw: Any?) -> UIImage? {
    guard let asset = kinescopeNonEmpty(raw) else {
        return nil
    }
    let key = kinescopeFlutterAssetKey?(asset) ?? asset
    if let path = Bundle.main.path(forResource: key, ofType: nil),
       let image = UIImage(contentsOfFile: path) {
        return image
    }
    return UIImage(named: asset)
}

/// ARGB integer from Dart `Color.toARGB32()`.
func kinescopeColor(_ raw: Any?) -> UIColor? {
    guard let number = raw as? NSNumber else {
        return nil
    }
    let argb = UInt32(truncatingIfNeeded: number.int64Value)
    return UIColor(
        red: CGFloat((argb >> 16) & 0xFF) / 255,
        green: CGFloat((argb >> 8) & 0xFF) / 255,
        blue: CGFloat(argb & 0xFF) / 255,
        alpha: CGFloat((argb >> 24) & 0xFF) / 255
    )
}

func kinescopeNonEmpty(_ raw: Any?) -> String? {
    let value = (raw as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
    return (value?.isEmpty == false) ? value : nil
}

final class KinescopeIosPlayerRegistry {
    private var sessions: [Int: KinescopeIosPlayerSession] = [:]
    private var nextId = 1
    var onEvent: (([String: Any]) -> Void)?

    func create(options: KinescopeIosPlayerOptions) -> Int {
        let id = nextId
        nextId += 1
        let session = KinescopeIosPlayerSession(id: id, options: options) { [weak self] payload in
            self?.onEvent?(payload)
        }
        sessions[id] = session
        session.emitStatus("init")
        return id
    }

    func session(_ id: Int) -> KinescopeIosPlayerSession? {
        sessions[id]
    }

    func allSessions() -> [KinescopeIosPlayerSession] {
        Array(sessions.values)
    }

    func dispose(_ id: Int) {
        guard let session = sessions.removeValue(forKey: id) else {
            return
        }
        session.teardown()
    }
}

final class KinescopeIosPlayerSession: NSObject, KinescopeVideoPlayerDelegate {
    let id: Int
    let options: KinescopeIosPlayerOptions
    private let onEvent: ([String: Any]) -> Void
    private(set) var player: KinescopeVideoPlayer?
    private weak var playerView: KinescopePlayerView?
    private var rememberedVolume: Float = 1

    init(id: Int, options: KinescopeIosPlayerOptions, onEvent: @escaping ([String: Any]) -> Void) {
        self.id = id
        self.options = options
        self.onEvent = onEvent
    }

    func loadVideo(_ videoId: String) {
        let next = KinescopeVideoPlayer(
            config: KinescopePlayerConfig(
                videoId: videoId,
                looped: options.loop,
                drmAuthToken: options.drmAuthToken,
                externalId: options.externalId,
                doNotTrack: options.doNotTrack,
                autopause: options.autopause,
                allowsBackgroundPlayback: options.allowsBackgroundPlayback,
                startTime: options.startTime,
                background: options.background,
                autofocus: options.autofocus
            )
        )
        replacePlayer(next)
        applyOptions(to: next)
        if let playerView {
            playerView.isHidden = false
            next.attach(view: playerView)
        }
        next.play()
    }

    func attach(view: KinescopePlayerView) {
        playerView = view
        view.isHidden = false
        player?.attach(view: view)
        holdScreen(true)
    }

    func detach(view: KinescopePlayerView) {
        guard playerView === view else {
            return
        }
        player?.detach(view: view)
        playerView = nil
        holdScreen(false)
    }

    func hideView() {
        player?.pause()
        playerView?.isHidden = true
        holdScreen(false)
    }

    func teardown() {
        holdScreen(false)
        player?.isNowPlayingEnabled = false
        player?.pause()
        player?.stop()
        if let playerView {
            player?.detach(view: playerView)
        }
        player = nil
        playerView = nil
    }

    var isFullscreen: Bool {
        player?.isFullscreen ?? false
    }

    /// Opens native fullscreen; works without the fullscreen button too.
    func enterFullscreen() {
        player?.enterFullscreen()
    }

    /// 1.0.4: `enterFullscreen()` no longer toggles, so closing goes through `exitFullscreen()`.
    func exitFullscreen() {
        player?.exitFullscreen()
    }

    func play() {
        player?.play()
    }

    /// `keepScreenOn`: holds the idle timer while the view is on screen,
    /// including the cover before a live broadcast starts and stalls.
    private func holdScreen(_ hold: Bool) {
        guard options.keepScreenOn else {
            return
        }
        if hold {
            KinescopeScreenAwake.acquire(self)
        } else {
            KinescopeScreenAwake.release(self)
        }
    }

    func pause() {
        player?.pause()
    }

    func stop() {
        player?.stop()
    }

    func seek(to seconds: TimeInterval) {
        player?.seek(to: seconds)
    }

    func currentTime() -> TimeInterval {
        player?.currentTime ?? 0
    }

    func duration() -> TimeInterval {
        player?.duration ?? 0
    }

    func setVolume(_ volume: Float) {
        let clamped = min(max(volume, 0), 1)
        if clamped > 0 {
            rememberedVolume = clamped
        }
        player?.setVolume(clamped)
        player?.isMuted = clamped == 0
    }

    // MARK: Speed, quality, audio and subtitle tracks

    func setPlaybackRate(_ rate: Float) {
        player?.setSpeed(rate)
    }

    var playbackRate: Float {
        player?.playbackSpeed ?? 1
    }

    var qualities: [String] {
        player?.availableQualities ?? []
    }

    var quality: String? {
        player?.selectedQuality
    }

    func selectQuality(_ name: String) {
        player?.selectQuality(named: name)
    }

    var audioTracks: [String] {
        player?.audioTracks ?? []
    }

    func selectAudioTrack(at index: Int) {
        player?.selectAudioTrack(at: index)
    }

    var subtitles: [String] {
        player?.subtitleTitles ?? []
    }

    var selectedSubtitle: String? {
        player?.selectedSubtitleTitle
    }

    func enableSubtitles(_ track: String?) {
        player?.enableSubtitles(track)
    }

    func disableSubtitles() {
        player?.disableSubtitles()
    }

    func mute() {
        if let volume = player?.volume, volume > 0 {
            rememberedVolume = volume
        }
        player?.isMuted = true
    }

    func unmute() {
        player?.isMuted = false
        if (player?.volume ?? 0) == 0 {
            player?.setVolume(rememberedVolume > 0 ? rememberedVolume : 1)
        }
    }

    func playerDidPlay() {
        emitStatus("playing")
    }

    func playerDidPause() {
        emitStatus("pause")
    }

    func playerDidStop() {
        emitStatus("pause")
    }

    func playerDidLoadVideo(error: Error?) {
        if error != nil {
            emitStatus("unknown")
            return
        }
        emitStatus("ready")
        // Needs the current item, so it goes after the load.
        if let preload = options.preload {
            player?.setPreload(preload)
        }
        if !options.autoplay {
            player?.pause()
        }
        if !options.playsinline {
            player?.enterFullscreen()
        }
    }

    func playerDidFinishPlaying() {
        emitStatus("ended")
    }

    // MARK: KinescopeSDK 1.0.7

    /// Fullscreen closed while the inline view had left the screen (Flutter rebuilt or
    /// removed the platform view). Move the picture to the view on screen now, or pause.
    func player(lostInlineContainerOf view: KinescopePlayerView) {
        if let current = playerView, current !== view, current.window != nil {
            player?.attach(view: current)
        } else {
            player?.pause()
        }
    }

    func playerDidExitFullscreen() {
        kinescopeStraightenInlineView(playerView)
    }

    func playerDidOpenCaptionSearch() {
        emit(["playerId": id, "type": "captionSearch", "open": true])
    }

    func playerDidCloseCaptionSearch() {
        emit(["playerId": id, "type": "captionSearch", "open": false])
    }

    /// Loads the subtitle list again without restarting the video. Track titles or an error.
    func reloadSubtitles(completion: @escaping (Result<[String], Error>) -> Void) {
        guard let player else {
            completion(.success([]))
            return
        }
        player.reloadSubtitles { result in
            switch result {
            case .success(let titles):
                completion(.success(titles))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func player(playbackPositionMovedTo time: TimeInterval) {
        let length = duration()
        let percent = length > 0 ? Int((time / length) * 100) : 0
        emit([
            "playerId": id,
            "type": "timeUpdate",
            "currentTime": time,
            "percent": percent,
        ])
    }

    func player(changedTimeControlStatusTo status: AVPlayer.TimeControlStatus) {
        switch status {
        case .playing:
            emitStatus("playing")
        case .paused:
            emitStatus("pause")
        case .waitingToPlayAtSpecifiedRate:
            emitStatus("waiting")
        @unknown default:
            break
        }
    }

    private func replacePlayer(_ next: KinescopeVideoPlayer) {
        if let playerView {
            player?.detach(view: playerView)
        }
        player?.isNowPlayingEnabled = false
        player?.pause()
        player?.stop()
        player = next
        next.setDelegate(delegate: self)
    }

    private func applyOptions(to player: KinescopeVideoPlayer) {
        player.setLoop(enabled: options.loop)
        if options.allowsBackgroundPlayback || options.nowPlayingEnabled {
            kinescopeActivatePlaybackAudioSession()
        }
        player.isNowPlayingEnabled = options.nowPlayingEnabled
        switch options.texttrack {
        case true?:
            player.enableSubtitles()
        case false?:
            player.disableSubtitles()
        case nil:
            break
        }
        if options.muted {
            player.isMuted = true
            player.setVolume(0)
        }
        if let maxVideoHeight = options.maxVideoHeight {
            player.setMaximumVideoHeight(maxVideoHeight)
        }
        let disabled = options.disabledPlayerOptions
        if !disabled.isEmpty {
            player.disableOptions(disabled)
        }
    }

    func emitStatus(_ status: String) {
        emit([
            "playerId": id,
            "type": "status",
            "status": status,
        ])
    }

    private func emit(_ payload: [String: Any]) {
        if Thread.isMainThread {
            onEvent(payload)
        } else {
            DispatchQueue.main.async { [onEvent] in
                onEvent(payload)
            }
        }
    }
}

/// Background playback and Now Playing need the `playback` category.
/// The app still needs the Audio background mode in `Info.plist`.
func kinescopeActivatePlaybackAudioSession() {
    let session = AVAudioSession.sharedInstance()
    guard session.category != .playback else {
        return
    }
    try? session.setCategory(.playback, mode: .moviePlayback)
    try? session.setActive(true)
}

/// Keeps the screen on while at least one player with `keepScreenOn` is on screen.
/// Restores the app's own `isIdleTimerDisabled` value when the last one goes.
enum KinescopeScreenAwake {
    private static var holders = Set<ObjectIdentifier>()
    private static var appValue = false

    static func acquire(_ holder: AnyObject) {
        let id = ObjectIdentifier(holder)
        guard !holders.contains(id) else {
            return
        }
        if holders.isEmpty {
            appValue = UIApplication.shared.isIdleTimerDisabled
        }
        holders.insert(id)
        UIApplication.shared.isIdleTimerDisabled = true
    }

    static func release(_ holder: AnyObject) {
        guard holders.remove(ObjectIdentifier(holder)) != nil, holders.isEmpty else {
            return
        }
        UIApplication.shared.isIdleTimerDisabled = appValue
    }
}

/// KinescopeSDK 1.0.7 moves the same player view into fullscreen and turns a landscape
/// video with a rotation transform. When the inline place it returns to is not where the
/// SDK expects it (a Flutter platform view after the page relaid out), the view comes back
/// still turned and sized for landscape. Put it back upright and fill the platform view.
func kinescopeStraightenInlineView(_ view: UIView?) {
    DispatchQueue.main.async {
        guard let view, let container = view.superview else {
            return
        }
        UIView.performWithoutAnimation {
            if view.transform != .identity {
                view.transform = .identity
            }
            view.translatesAutoresizingMaskIntoConstraints = true
            view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            if view.frame != container.bounds {
                view.frame = container.bounds
            }
            view.layoutIfNeeded()
        }
    }
}
