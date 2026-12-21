import AVFoundation
import Flutter
import KinescopeSDK
import Metal
import ObjectiveC
import UIKit

public class FlutterKinescopeSdkPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
    private let registry = KinescopeIosPlayerRegistry()
    private let downloads = KinescopeIosDownloads()
    private let downloadEvents = KinescopeEventRelay()
    private var methodChannel: FlutterMethodChannel?
    private var fullscreenTimer: Timer?
    private var fullscreenStates: [Int: Bool] = [:]
    private var offlineSessions: [String: KinescopeIosOfflineSession] = [:]
    private var offlineFullscreen: [String: Bool] = [:]
    private var homeIndicatorHidden = false
    private var apiKey: String?
    private var referer = "https://kinescope.io/"
    private var endpoint = "https://kinescope.io/"
    private var userAgent: String?
    private var appliedApiKey: String?
    private var appliedReferer: String?
    private var appliedEndpoint: String?
    private var appliedUserAgent: String?

    /// The orientations for `application(_:supportedInterfaceOrientationsFor:)` in the app's
    /// `AppDelegate`: the top view controller's ones within `Info.plist`. KinescopeSDK fullscreen
    /// needs this to turn the window for a landscape video, as in the KinescopeSDK example app.
    ///
    /// ```swift
    /// override func application(_ application: UIApplication,
    ///                  supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
    ///     FlutterKinescopeSdkPlugin.supportedInterfaceOrientations(for: window)
    /// }
    /// ```
    public static func supportedInterfaceOrientations(for window: UIWindow?) -> UIInterfaceOrientationMask {
        KinescopeOrientationBridge.mask(for: window)
    }

    public static func register(with registrar: FlutterPluginRegistrar) {
        let instance = FlutterKinescopeSdkPlugin()
        kinescopeFlutterAssetKey = { asset in
            registrar.lookupKey(forAsset: asset)
        }
        let channel = FlutterMethodChannel(
            name: "flutter_kinescope_sdk",
            binaryMessenger: registrar.messenger()
        )
        instance.methodChannel = channel
        registrar.addMethodCallDelegate(instance, channel: channel)

        let playerEvents = FlutterEventChannel(
            name: "flutter_kinescope_sdk/player_events",
            binaryMessenger: registrar.messenger()
        )
        playerEvents.setStreamHandler(instance)

        let downloadEvents = FlutterEventChannel(
            name: "flutter_kinescope_sdk/download_events",
            binaryMessenger: registrar.messenger()
        )
        downloadEvents.setStreamHandler(instance.downloadEvents)
        instance.downloads.onEvent = { [weak instance] payload in
            instance?.downloadEvents.sink?(payload)
        }

        registrar.register(
            KinescopeIosPlayerViewFactory(registry: instance.registry),
            withId: "kinescope-player-view"
        )
        registrar.register(
            KinescopeIosOfflineViewFactory(plugin: instance),
            withId: "kinescope-offline-player-view"
        )

        instance.registry.onEvent = { [weak instance] payload in
            instance?.playerEventSink?(payload)
        }
        instance.applySdkConfig()
        instance.startFullscreenPolling()
        KinescopeOrientationBridge.install()
    }

    private var playerEventSink: FlutterEventSink?

    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        playerEventSink = events
        return nil
    }

    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        playerEventSink = nil
        return nil
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "configure":
            let args = call.arguments as? [String: Any]
            // An empty key clears it (KinescopeOfflineDownload.clearApiKey).
            let key = (args?["apiKey"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            apiKey = (key?.isEmpty == false) ? key : nil
            applySdkConfig()
            result(nil)
        case "createPlayer":
            let options = KinescopeIosPlayerOptions(args: call.arguments as? [String: Any])
            // KinescopeConfig is global in the SDK: the last player's values win.
            if let referer = options.referer {
                self.referer = referer
            }
            if let endpoint = options.endpoint {
                self.endpoint = endpoint
            }
            if let userAgent = options.userAgent {
                self.userAgent = userAgent
            }
            applySdkConfig()
            result(registry.create(options: options))
        case "disposePlayer":
            if let playerId = playerId(from: call.arguments) {
                fullscreenStates.removeValue(forKey: playerId)
                registry.dispose(playerId)
            }
            result(nil)
        case "hidePlayerView":
            if let playerId = playerId(from: call.arguments) {
                registry.session(playerId)?.hideView()
            }
            result(nil)
        case "getNativeSdkVersion":
            result(Kinescope.sdkVersion)
        case "warmUp":
            KinescopeIosWarmup.start()
            result(nil)
        case "reloadSubtitles":
            guard let session = session(for: call.arguments) else {
                result([String]())
                return
            }
            session.reloadSubtitles { outcome in
                DispatchQueue.main.async {
                    switch outcome {
                    case .success(let titles):
                        result(titles)
                    case .failure(let error):
                        result(FlutterError(code: "SUBTITLES_FAILED",
                                            message: String(describing: error),
                                            details: nil))
                    }
                }
            }
        case "enterFullscreen":
            if let playerId = playerId(from: call.arguments) {
                registry.session(playerId)?.enterFullscreen()
            }
            result(nil)
        case "exitFullscreen":
            // Returns whether the player really was in fullscreen, so Back in
            // Flutter can pop the route when the fullscreen flag was stale.
            let session = playerId(from: call.arguments).flatMap { registry.session($0) }
            let wasFullscreen = session?.isFullscreen ?? false
            session?.exitFullscreen()
            result(wasFullscreen)
        case "loadVideo":
            let args = call.arguments as? [String: Any]
            guard
                let playerId = playerId(from: args?["playerId"]),
                let videoId = args?["videoId"] as? String,
                let session = registry.session(playerId)
            else {
                result(FlutterError(code: "LOAD_FAILED", message: "Player not found", details: nil))
                return
            }
            applySdkConfig()
            session.loadVideo(videoId)
            result(nil)
        case "play":
            session(for: call.arguments)?.play()
            result(nil)
        case "pause":
            session(for: call.arguments)?.pause()
            result(nil)
        case "stop":
            session(for: call.arguments)?.stop()
            result(nil)
        case "seekTo":
            let args = call.arguments as? [String: Any]
            let positionMs = (args?["positionMs"] as? NSNumber)?.doubleValue ?? 0
            session(for: args?["playerId"])?.seek(to: positionMs / 1000)
            result(nil)
        case "getCurrentTime":
            result(session(for: call.arguments)?.currentTime() ?? 0)
        case "getDuration":
            result(session(for: call.arguments)?.duration() ?? 0)
        case "setVolume":
            let args = call.arguments as? [String: Any]
            let volume = (args?["volume"] as? NSNumber)?.floatValue ?? 1
            session(for: args?["playerId"])?.setVolume(volume)
            result(nil)
        case "mute":
            session(for: call.arguments)?.mute()
            result(nil)
        case "setPlaybackRate":
            let args = call.arguments as? [String: Any]
            if let rate = (args?["rate"] as? NSNumber)?.floatValue {
                session(for: args?["playerId"])?.setPlaybackRate(rate)
            }
            result(nil)
        case "getPlaybackRate":
            let args = call.arguments as? [String: Any]
            result(Double(session(for: args?["playerId"])?.playbackRate ?? 1))
        case "getQualities":
            let args = call.arguments as? [String: Any]
            result(session(for: args?["playerId"])?.qualities ?? [])
        case "getQuality":
            let args = call.arguments as? [String: Any]
            result(session(for: args?["playerId"])?.quality)
        case "setQuality":
            let args = call.arguments as? [String: Any]
            if let name = args?["name"] as? String {
                session(for: args?["playerId"])?.selectQuality(name)
            }
            result(nil)
        case "getAudioTracks":
            let args = call.arguments as? [String: Any]
            result(session(for: args?["playerId"])?.audioTracks ?? [])
        case "setAudioTrack":
            let args = call.arguments as? [String: Any]
            if let index = (args?["index"] as? NSNumber)?.intValue {
                session(for: args?["playerId"])?.selectAudioTrack(at: index)
            }
            result(nil)
        case "getSubtitles":
            let args = call.arguments as? [String: Any]
            result(session(for: args?["playerId"])?.subtitles ?? [])
        case "getSelectedSubtitle":
            let args = call.arguments as? [String: Any]
            result(session(for: args?["playerId"])?.selectedSubtitle)
        case "enableSubtitles":
            let args = call.arguments as? [String: Any]
            session(for: args?["playerId"])?.enableSubtitles(args?["track"] as? String)
            result(nil)
        case "disableSubtitles":
            let args = call.arguments as? [String: Any]
            session(for: args?["playerId"])?.disableSubtitles()
            result(nil)
        case "unmute":
            session(for: call.arguments)?.unmute()
            result(nil)
        case "initializeDownloads":
            applySdkConfig()
            downloads.ensureAttached()
            result(nil)
        case "ensureDownloadPermissions":
            result(true)
        case "listDownloadQualities":
            let args = call.arguments as? [String: Any]
            applySdkConfig()
            guard let videoId = args?["videoId"] as? String, !videoId.isEmpty else {
                result(FlutterError(code: "QUALITIES_FAILED", message: "Missing video id", details: nil))
                return
            }
            downloads.listQualities(videoId: videoId, result: result)
        case "listDownloadQualitiesFromUrl":
            let args = call.arguments as? [String: Any]
            applySdkConfig()
            guard let url = args?["url"] as? String, !url.isEmpty else {
                result(FlutterError(code: "QUALITIES_FAILED", message: "Missing download link", details: nil))
                return
            }
            downloads.listQualitiesFromUrl(url, result: result)
        case "downloadVideo":
            let args = call.arguments as? [String: Any]
            applySdkConfig()
            guard let videoId = args?["videoId"] as? String, !videoId.isEmpty else {
                result(FlutterError(code: "DOWNLOAD_FAILED", message: "Missing video id", details: nil))
                return
            }
            downloads.downloadVideo(
                videoId: videoId,
                height: kinescopeInt(args?["videoHeightPx"]),
                qualityHint: args?["qualityHint"] as? String,
                result: result
            )
        case "downloadFromUrl":
            let args = call.arguments as? [String: Any]
            applySdkConfig()
            guard let url = args?["url"] as? String, !url.isEmpty else {
                result(FlutterError(code: "DOWNLOAD_FAILED", message: "Missing download link", details: nil))
                return
            }
            downloads.downloadFromUrl(
                url,
                height: kinescopeInt(args?["videoHeightPx"]),
                qualityHint: args?["qualityHint"] as? String,
                title: args?["title"] as? String,
                result: result
            )
        case "startDownload":
            let args = call.arguments as? [String: Any]
            applySdkConfig()
            if let contentId = args?["contentId"] as? String,
               let manifest = args?["manifestUri"] as? String {
                downloads.startDownload(
                    contentId: contentId,
                    manifest: manifest,
                    height: kinescopeInt(args?["videoHeightPx"]),
                    qualityHint: args?["qualityHint"] as? String
                )
            }
            result(nil)
        case "getAllDownloads":
            applySdkConfig()
            result(downloads.allDownloads())
        case "getCompletedDownloads":
            applySdkConfig()
            result(downloads.allDownloads().filter { $0["state"] as? String == "completed" })
        case "getDownload":
            applySdkConfig()
            result(downloads.download(id: call.arguments as? String ?? ""))
        case "removeDownload":
            applySdkConfig()
            if let videoId = call.arguments as? String {
                downloads.remove(videoId: videoId)
            }
            result(nil)
        case "getVideoCatalog":
            applySdkConfig()
            downloads.catalog(result: result)
        case "hideOfflinePlayerView":
            if let contentId = call.arguments as? String {
                offlineSessions[contentId]?.hide()
            }
            result(nil)
        case "exitOfflineFullscreen":
            let session = (call.arguments as? String).flatMap { offlineSessions[$0] }
            let wasFullscreen = session?.isFullscreen ?? false
            session?.exitFullscreen()
            result(wasFullscreen)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func session(for arguments: Any?) -> KinescopeIosPlayerSession? {
        guard let playerId = playerId(from: arguments) else {
            return nil
        }
        return registry.session(playerId)
    }

    private func playerId(from arguments: Any?) -> Int? {
        if let map = arguments as? [String: Any] {
            return kinescopeInt(map["playerId"])
        }
        return kinescopeInt(arguments)
    }

    private func applySdkConfig() {
        if appliedApiKey == apiKey,
           appliedReferer == referer,
           appliedEndpoint == endpoint,
           appliedUserAgent == userAgent,
           Kinescope.shared.config != nil {
            return
        }
        appliedApiKey = apiKey
        appliedReferer = referer
        appliedEndpoint = endpoint
        appliedUserAgent = userAgent
        Kinescope.shared.setConfig(
            KinescopeConfig(endpoint: endpoint, referer: referer, apiKey: apiKey, userAgent: userAgent)
        )
        // 1.0.5+: setConfig keeps the downloaders and their delegates, nothing to re-attach.
    }

    func attachOffline(contentId: String, view: KinescopePlayerView) {
        applySdkConfig()
        offlineSessions[contentId]?.detach(view: view)
        guard let fileURL = downloads.localFile(for: contentId) else {
            return
        }
        let session = KinescopeIosOfflineSession(
            contentId: contentId,
            view: view,
            fileURL: fileURL,
            qualityName: downloads.savedQualityName(for: contentId)
        )
        session.start()
        offlineSessions[contentId] = session
    }

    func detachOffline(contentId: String, view: KinescopePlayerView) {
        guard let session = offlineSessions[contentId], session.owns(view) else {
            return
        }
        session.detach(view: view)
        offlineSessions.removeValue(forKey: contentId)
        offlineFullscreen.removeValue(forKey: contentId)
    }

    private func startFullscreenPolling() {
        fullscreenTimer?.invalidate()
        let timer = Timer(timeInterval: 0.3, repeats: true) { [weak self] _ in
            self?.pollFullscreen()
        }
        RunLoop.main.add(timer, forMode: .common)
        fullscreenTimer = timer
    }

    private func pollFullscreen() {
        var liveIds = Set<Int>()
        for session in registry.allSessions() {
            liveIds.insert(session.id)
            let fullscreen = session.isFullscreen
            let previous = fullscreenStates[session.id] ?? false
            guard fullscreen != previous else {
                continue
            }
            fullscreenStates[session.id] = fullscreen
            methodChannel?.invokeMethod(
                fullscreen ? "onEnterFullscreen" : "onExitFullscreen",
                arguments: ["playerId": session.id]
            )
        }
        fullscreenStates = fullscreenStates.filter { liveIds.contains($0.key) }

        var liveOffline = Set<String>()
        for (contentId, session) in offlineSessions {
            liveOffline.insert(contentId)
            let fullscreen = session.isFullscreen
            let previous = offlineFullscreen[contentId] ?? false
            guard fullscreen != previous else {
                continue
            }
            offlineFullscreen[contentId] = fullscreen
            methodChannel?.invokeMethod(
                fullscreen ? "onEnterFullscreen" : "onExitFullscreen",
                arguments: ["contentId": contentId]
            )
        }
        offlineFullscreen = offlineFullscreen.filter { liveOffline.contains($0.key) }

        let anyFullscreen = fullscreenStates.values.contains(true) || offlineFullscreen.values.contains(true)
        if anyFullscreen != homeIndicatorHidden {
            homeIndicatorHidden = anyFullscreen
            Self.setFlutterHomeIndicatorHidden(anyFullscreen)
        }
    }

    /// Fullscreen is presented over the Flutter screen, and iOS takes the home indicator setting from the
    /// FlutterViewController under it, which keeps the indicator on. The engine hides it on this notification.
    private static func setFlutterHomeIndicatorHidden(_ hidden: Bool) {
        let name = hidden ? "FlutterViewControllerHideHomeIndicator" : "FlutterViewControllerShowHomeIndicator"
        NotificationCenter.default.post(name: Notification.Name(name), object: nil)
    }
}

final class KinescopeIosPlayerViewFactory: NSObject, FlutterPlatformViewFactory {
    private let registry: KinescopeIosPlayerRegistry

    init(registry: KinescopeIosPlayerRegistry) {
        self.registry = registry
    }

    func create(
        withFrame frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?
    ) -> FlutterPlatformView {
        KinescopeIosPlayerPlatformView(
            frame: frame,
            arguments: args as? [String: Any],
            registry: registry
        )
    }

    func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
        FlutterStandardMessageCodec.sharedInstance()
    }
}

final class KinescopeIosPlayerPlatformView: NSObject, FlutterPlatformView {
    private let playerView: KinescopePlayerView
    private let registry: KinescopeIosPlayerRegistry
    private let playerId: Int?

    init(frame: CGRect, arguments: [String: Any]?, registry: KinescopeIosPlayerRegistry) {
        self.registry = registry
        playerId = kinescopeInt(arguments?["playerId"])
        let options = playerId.flatMap { registry.session($0)?.options }
        let created = KinescopePlayerView()
        created.frame = frame
        created.setLayout(with: options?.viewConfiguration ?? .default)
        if let keyboardShortcuts = options?.keyboardShortcuts {
            created.keyboardShortcutsEnabled = keyboardShortcuts
        }
        if let showsPlaybackRateSetting = options?.showsPlaybackRateSetting {
            created.showsPlaybackRateSetting = showsPlaybackRateSetting
        }
        playerView = created
        super.init()
        playerView.backgroundColor = options?.transparentBackground == true ? .clear : .black
        playerView.clipsToBounds = true
        if let playerId {
            registry.session(playerId)?.attach(view: playerView)
        }
    }

    func view() -> UIView {
        playerView
    }

    deinit {
        if let playerId {
            registry.session(playerId)?.detach(view: playerView)
        }
    }
}

final class KinescopeIosOfflineViewFactory: NSObject, FlutterPlatformViewFactory {
    private let plugin: FlutterKinescopeSdkPlugin

    init(plugin: FlutterKinescopeSdkPlugin) {
        self.plugin = plugin
    }

    func create(
        withFrame frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?
    ) -> FlutterPlatformView {
        KinescopeIosOfflinePlatformView(
            frame: frame,
            arguments: args as? [String: Any],
            plugin: plugin
        )
    }

    func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
        FlutterStandardMessageCodec.sharedInstance()
    }
}

final class KinescopeIosOfflinePlatformView: NSObject, FlutterPlatformView {
    private let playerView: KinescopePlayerView
    private let plugin: FlutterKinescopeSdkPlugin
    private let contentId: String?

    init(frame: CGRect, arguments: [String: Any]?, plugin: FlutterKinescopeSdkPlugin) {
        self.plugin = plugin
        contentId = arguments?["contentId"] as? String
        let created = KinescopePlayerView()
        created.frame = frame
        created.setLayout(with: .default)
        playerView = created
        super.init()
        playerView.backgroundColor = .black
        playerView.clipsToBounds = true
        if let contentId, !contentId.isEmpty {
            plugin.attachOffline(contentId: contentId, view: playerView)
        }
    }

    func view() -> UIView {
        playerView
    }

    deinit {
        if let contentId {
            plugin.detachOffline(contentId: contentId, view: playerView)
        }
    }
}

final class KinescopeIosOfflineSession: KinescopeVideoPlayerDelegate {
    private weak var playerView: KinescopePlayerView?
    private var player: KinescopeVideoPlayer?
    private let qualityName: String?
    private var didPinQuality = false

    init(contentId: String, view: KinescopePlayerView, fileURL: URL, qualityName: String?) {
        playerView = view
        self.qualityName = qualityName
        let created = KinescopeVideoPlayer(
            config: KinescopePlayerConfig(videoId: contentId, localPlaybackURL: fileURL)
        )
        player = created
    }

    func start() {
        guard let player, let playerView else {
            return
        }
        player.setDelegate(delegate: self)
        player.attach(view: playerView)
        player.play()
    }

    func playerDidLoadVideo(error: Error?) {
        guard error == nil else {
            return
        }
        pinQuality()
    }

    func playerDidExitFullscreen() {
        kinescopeStraightenInlineView(playerView)
    }

    /// Same as Android offline playback: keep the downloaded rendition and show it on the gear.
    private func pinQuality() {
        guard !didPinQuality, let qualityName else {
            return
        }
        let trimmed = qualityName.trimmingCharacters(in: .whitespacesAndNewlines)
        let digits = trimmed.filter(\.isNumber)
        // "1080" would be rewritten to "1080p" and miss the asset, switching playback to the network.
        guard !trimmed.isEmpty, digits != trimmed else {
            return
        }
        didPinQuality = true
        DispatchQueue.main.async { [weak self] in
            self?.player?.selectQuality(named: qualityName)
        }
    }

    func owns(_ view: KinescopePlayerView) -> Bool {
        playerView === view
    }

    func hide() {
        player?.pause()
        playerView?.isHidden = true
    }

    func detach(view: KinescopePlayerView) {
        guard playerView === view else {
            return
        }
        player?.pause()
        player?.stop()
        player?.detach(view: view)
        player = nil
        playerView = nil
    }

    var isFullscreen: Bool {
        player?.isFullscreen ?? false
    }

    func exitFullscreen() {
        player?.exitFullscreen()
    }
}

private func kinescopeInt(_ raw: Any?) -> Int? {
    switch raw {
    case let value as Int:
        return value
    case let value as Int64:
        return Int(value)
    case let value as NSNumber:
        return Int(truncating: value)
    default:
        return nil
    }
}

/// The first player after an install pays for the media server, the player
/// images and the first chrome layout. Same idea as `PlaybackWarmup` in the
/// KinescopeSDK example app: do it while the app is idle, before the first tap.
enum KinescopeIosWarmup {
    private static var started = false
    /// Keeps the media process up so the first real player does not start it.
    private static var idlePlayer: AVPlayer?

    static func start() {
        guard !started else {
            return
        }
        started = true
        DispatchQueue.main.async {
            idlePlayer = AVPlayer()
            // Builds the default chrome once: images, fonts and layout get cached.
            let view = KinescopePlayerView()
            view.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 211)
            view.setLayout(with: .default)
            view.layoutIfNeeded()
        }
        DispatchQueue.global(qos: .utility).async {
            // The first scaled image decode creates the Metal device; do it off the main thread.
            _ = MTLCreateSystemDefaultDevice()
        }
    }
}

/// KinescopeSDK presents fullscreen with `.overFullScreen` and drives rotation from its
/// fullscreen controller: the landscape turn animation keeps the window upright while the
/// picture turns, then asks for landscape. UIKit lets a controller presented over full screen
/// decide the orientation only through the app mask, so the SDK example returns the top
/// controller's mask from `application(_:supportedInterfaceOrientationsFor:)`.
/// `FlutterAppDelegate` does not, so the window stayed upright and the video sideways.
/// The plugin adds that method to the app delegate when the app has none of its own.
enum KinescopeOrientationBridge {
    private static var installed = false

    static func install() {
        guard !installed, let delegate = UIApplication.shared.delegate,
              let delegateClass = object_getClass(delegate) else {
            return
        }
        installed = true
        let selector = #selector(UIApplicationDelegate.application(_:supportedInterfaceOrientationsFor:))
        // The app decides itself: it should return the top controller's mask, see doc/ios-native.md.
        guard !delegate.responds(to: selector) else {
            kinescopeDebugLog("orientation: app delegate \(delegateClass) has its own supportedInterfaceOrientationsFor")
            return
        }
        let block: @convention(block) (AnyObject, UIApplication, UIWindow?) -> UInt = { _, _, window in
            KinescopeOrientationBridge.mask(for: window).rawValue
        }
        guard class_addMethod(delegateClass, selector, imp_implementationWithBlock(block), "Q@:@@") else {
            kinescopeDebugLog("orientation: could not add supportedInterfaceOrientationsFor to \(delegateClass)")
            return
        }
        // UIApplication reads which optional methods its delegate has when the delegate is set.
        UIApplication.shared.delegate = delegate
        kinescopeDebugLog("orientation: added supportedInterfaceOrientationsFor to \(delegateClass)")
    }

    /// The top controller's orientations within the ones the app declares in Info.plist.
    /// Outside fullscreen that is the Flutter view controller, so `SystemChrome`
    /// preferred orientations keep working.
    static func mask(for window: UIWindow?) -> UIInterfaceOrientationMask {
        let declared = declaredMask
        guard let root = window?.rootViewController else {
            return declared
        }
        let top = topViewController(from: root)
        let mask = top.supportedInterfaceOrientations.intersection(declared)
        kinescopeDebugLog("orientation: mask \(mask.rawValue) from \(type(of: top)), Info.plist \(declared.rawValue)")
        return mask.isEmpty ? declared : mask
    }

    private static func topViewController(from controller: UIViewController) -> UIViewController {
        if let presented = controller.presentedViewController,
           !presented.isBeingDismissed,
           !(presented is UIAlertController) {
            return topViewController(from: presented)
        }
        if let navigation = controller as? UINavigationController, let visible = navigation.visibleViewController {
            return topViewController(from: visible)
        }
        if let tab = controller as? UITabBarController, let selected = tab.selectedViewController {
            return topViewController(from: selected)
        }
        return controller
    }

    private static let declaredMask: UIInterfaceOrientationMask = {
        let info = Bundle.main.infoDictionary ?? [:]
        let pad = UIDevice.current.userInterfaceIdiom == .pad
        let names = (pad ? info["UISupportedInterfaceOrientations~ipad"] as? [String] : nil)
            ?? info["UISupportedInterfaceOrientations"] as? [String]
            ?? []
        var mask: UIInterfaceOrientationMask = []
        for name in names {
            switch name {
            case "UIInterfaceOrientationPortrait": mask.insert(.portrait)
            case "UIInterfaceOrientationPortraitUpsideDown": mask.insert(.portraitUpsideDown)
            case "UIInterfaceOrientationLandscapeLeft": mask.insert(.landscapeLeft)
            case "UIInterfaceOrientationLandscapeRight": mask.insert(.landscapeRight)
            default: break
            }
        }
        return mask.isEmpty ? .allButUpsideDown : mask
    }()
}

/// Debug builds only: shows in the `flutter run` output and the Xcode console.
func kinescopeDebugLog(_ message: @autoclosure () -> String) {
    #if DEBUG
    NSLog("[KinescopeFlutter] %@", message())
    #endif
}
