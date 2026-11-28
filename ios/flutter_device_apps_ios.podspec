Pod::Spec.new do |s|
  s.name             = 'flutter_device_apps_ios'
  s.version          = '1.0.0'
  s.summary          = 'Open iOS Universal Links, custom URL schemes, App Store pages, and Settings from Flutter.'
  s.homepage         = 'https://github.com/okmsbun/flutter_device_apps_ios'
  s.license          = { :file => '../LICENSE' }
  s.author           = 'okmsbun'
  s.source           = { :path => '.' }
  s.source_files     = 'flutter_device_apps_ios/Sources/flutter_device_apps_ios/**/*.swift'
  s.dependency 'Flutter'
  s.platform         = :ios, '13.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version    = '5.0'
end
