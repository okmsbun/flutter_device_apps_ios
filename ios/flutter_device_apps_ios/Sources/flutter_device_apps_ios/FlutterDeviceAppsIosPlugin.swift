import Flutter
import UIKit

public final class FlutterDeviceAppsIosPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "flutter_device_apps_ios/methods", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(FlutterDeviceAppsIosPlugin(), channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "openApp" else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard let value = call.arguments as? String,
          let url = URL(string: value),
          let scheme = url.scheme?.lowercased(),
          scheme == "http" || scheme == "https",
          url.host?.isEmpty == false else {
      result(FlutterError(code: "ARG", message: "Expected an HTTP(S) URL with a host", details: nil))
      return
    }

    DispatchQueue.main.async {
      UIApplication.shared.open(url, options: [.universalLinksOnly: true]) { opened in
        result(opened)
      }
    }
  }
}
