Pod::Spec.new do |s|
  s.name             = 'flutter_kinescope_sdk'
  s.version          = '0.2.8'
  s.summary          = 'Flutter plugin for the Kinescope player.'
  s.description      = <<-DESC
Native iOS player backed by KinescopeSDK 1.0.8.
                       DESC
  s.homepage         = 'https://kinescope.io/'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Kinescope' => 'support@kinescope.io' }
  s.source           = { :path => '.' }
  s.source_files = 'flutter_kinescope_sdk/Sources/flutter_kinescope_sdk/**/*.swift'
  s.dependency 'Flutter'
  # KinescopeSDK 1.0.8 is a git tag, not on CocoaPods Trunk (Trunk has only old
  # versions and takes no new ones). Swift Package Manager is recommended; with
  # CocoaPods the app Podfile must include:
  #   pod 'KinescopeSDK', :git => 'https://github.com/kinescope/ios-kinescope-player.git', :tag => '1.0.8'
  # The minimum version makes `pod install` stop with a clear message when the
  # old Trunk version would be picked instead of failing at compile time.
  s.dependency 'KinescopeSDK', '>= 1.0.8'
  s.platform = :ios, '15.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version = '5.0'
end
