import Flutter
import UIKit

public final class FlutterDeviceAppsIosPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "flutter_device_apps_ios/methods", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(FlutterDeviceAppsIosPlugin(), channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    DispatchQueue.main.async {
      switch call.method {
      case "openApp":
        self.openApp(call.arguments, result: result)
      case "openAppStore":
        self.openAppStore(call.arguments, result: result)
      case "openAppStoreReview":
        self.openAppStore(call.arguments, query: "?action=write-review", result: result)
      case "openAppSettings", "openNotificationSettings", "openDefaultApplicationsSettings":
        guard call.arguments == nil else {
          result(self.argumentError("Expected no arguments"))
          return
        }
        self.openSettings(call.method, result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func openApp(_ argument: Any?, result: @escaping FlutterResult) {
    guard let value = argument as? String,
          let url = URL(string: value),
          url.absoluteString == value,
          let scheme = url.scheme?.lowercased() else {
      result(argumentError("Expected a valid URL with a scheme"))
      return
    }

    if scheme == "http" || scheme == "https" {
      guard hasValidWebHost(url) else {
        result(argumentError("Expected an HTTP(S) URL with a valid host"))
        return
      }
      open(url, options: [.universalLinksOnly: true], result: result)
    } else {
      open(url, result: result)
    }
  }

  private func hasValidWebHost(_ url: URL) -> Bool {
    guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
          let host = components.host, !host.isEmpty,
          let encodedHost = components.percentEncodedHost else {
      return false
    }

    let invalidHostCharacters = CharacterSet.whitespacesAndNewlines
      .union(.controlCharacters)
      .union(CharacterSet(charactersIn: "%/?#@\\"))
    return host.rangeOfCharacter(from: invalidHostCharacters) == nil
      && encodedHost.range(of: "%(3a|5b|5d)", options: [.regularExpression, .caseInsensitive]) == nil
      && (components.port.map { (0...65535).contains($0) } ?? (components.rangeOfPort == nil))
  }

  private func openAppStore(_ argument: Any?, query: String = "", result: @escaping FlutterResult) {
    guard let id = argument as? String,
          !id.isEmpty,
          id.utf8.allSatisfy({ (48...57).contains($0) }) else {
      result(argumentError("Expected an App Store ID containing only digits"))
      return
    }

    openDestination("https://apps.apple.com/app/id\(id)\(query)", result: result)
  }

  private func openSettings(_ method: String, result: @escaping FlutterResult) {
    let destination: String
    switch method {
    case "openAppSettings":
      destination = UIApplication.openSettingsURLString
    case "openNotificationSettings":
      guard #available(iOS 16.0, *) else {
        result(false)
        return
      }
      destination = UIApplication.openNotificationSettingsURLString
    case "openDefaultApplicationsSettings":
      guard #available(iOS 18.3, *) else {
        result(false)
        return
      }
      destination = UIApplication.openDefaultApplicationsSettingsURLString
    default:
      result(FlutterMethodNotImplemented)
      return
    }
    openDestination(destination, result: result)
  }

  private func openDestination(_ destination: String, result: @escaping FlutterResult) {
    guard let url = URL(string: destination) else {
      result(FlutterError(code: "URL", message: "Unable to construct the destination URL", details: nil))
      return
    }
    open(url, result: result)
  }

  private func open(
    _ url: URL, options: [UIApplication.OpenExternalURLOptionsKey: Any] = [:],
    result: @escaping FlutterResult
  ) {
    UIApplication.shared.open(url, options: options) { opened in
      result(opened)
    }
  }

  private func argumentError(_ message: String) -> FlutterError {
    FlutterError(code: "ARG", message: message, details: nil)
  }
}
