import AVFoundation
import Flutter
import UIKit
import flutter_kinescope_sdk

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Picture-in-Picture starts only with the `playback` audio session, as in the KinescopeSDK
    // example. Off the main thread: the audio session talks to the system and slows the launch.
    DispatchQueue.global(qos: .userInitiated).async {
      try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }

  // KinescopeSDK fullscreen turns the window for a landscape video from its own controller,
  // presented over full screen. UIKit lets it do that only through the app mask, as in the
  // KinescopeSDK example: return the top view controller's orientations.
  override func application(
    _ application: UIApplication,
    supportedInterfaceOrientationsFor window: UIWindow?
  ) -> UIInterfaceOrientationMask {
    return FlutterKinescopeSdkPlugin.supportedInterfaceOrientations(for: window)
  }
}
