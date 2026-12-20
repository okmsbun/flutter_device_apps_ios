import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Opens app URLs, App Store pages, and Settings destinations on iOS.
abstract final class FlutterDeviceAppsIos {
  static const _channel = MethodChannel('flutter_device_apps_ios/methods');

  static final _invalidHostCharacters = RegExp(r'[\x00-\x20\x7f\s%/?#@\[\]\\]');
  static final _encodedHostDelimiters = RegExp(
    r'%(?:3a|5b|5d)',
    caseSensitive: false,
  );
  static final _nonDigits = RegExp(r'[^0-9]');

  /// Opens [url] and returns whether iOS opened it.
  ///
  /// HTTP(S) links require a host and open only as Universal Links, without
  /// browser fallback. Custom URL schemes use standard iOS URL handling.
  /// An invalid URL throws [ArgumentError].
  static Future<bool> openApp(Uri url) async {
    _checkPlatform();
    if (!url.hasScheme) {
      throw ArgumentError.value(url, 'url', 'Expected a URL with a scheme');
    }
    if ((url.isScheme('http') || url.isScheme('https')) &&
        !_hasValidWebHost(url)) {
      throw ArgumentError.value(
        url,
        'url',
        'Expected an HTTP(S) URL with a valid host',
      );
    }
    return _invoke('openApp', url.toString());
  }

  /// Opens the App Store page for [appStoreId] and reports whether iOS opened it.
  ///
  /// [appStoreId] must contain only ASCII digits, without the `id` prefix.
  /// An invalid ID throws [ArgumentError].
  static Future<bool> openAppStore({required String appStoreId}) =>
      _openAppStore('openAppStore', appStoreId);

  /// Opens the App Store page where the user can write a review of [appStoreId],
  /// and reports whether iOS opened it.
  ///
  /// Call this from a user action, such as a "Rate this app" button. The result
  /// does not indicate whether the user submitted a review.
  ///
  /// [appStoreId] must contain only ASCII digits, without the `id` prefix.
  /// An invalid ID throws [ArgumentError].
  static Future<bool> openAppStoreReview({required String appStoreId}) =>
      _openAppStore('openAppStoreReview', appStoreId);

  static Future<bool> _openAppStore(String method, String appStoreId) async {
    _checkPlatform();
    if (appStoreId.isEmpty || _nonDigits.hasMatch(appStoreId)) {
      throw ArgumentError.value(
        appStoreId,
        'appStoreId',
        'Expected an App Store ID containing only digits',
      );
    }
    return _invoke(method, appStoreId);
  }

  /// Opens the host app's Settings page and reports whether iOS opened it.
  static Future<bool> openAppSettings() => _openSettings('openAppSettings');

  /// Opens the host app's notification Settings on iOS 16.0 or later.
  ///
  /// Returns false on earlier versions or when iOS cannot open the page.
  static Future<bool> openNotificationSettings() =>
      _openSettings('openNotificationSettings');

  /// Opens the global Default Apps settings panel on iOS 18.3 or later.
  ///
  /// Users choose defaults in Settings. Available options depend on the iOS
  /// version, region, and Apple's eligibility requirements. Returns false on
  /// earlier versions or when iOS cannot open the panel.
  static Future<bool> openDefaultApplicationsSettings() =>
      _openSettings('openDefaultApplicationsSettings');

  static Future<bool> _openSettings(String method) async {
    _checkPlatform();
    return _invoke(method);
  }

  static bool _hasValidWebHost(Uri url) {
    final host = url.host;
    if (host.isEmpty ||
        url.port > 65535 ||
        _encodedHostDelimiters.hasMatch(host)) {
      return false;
    }
    try {
      return !_invalidHostCharacters.hasMatch(Uri.decodeComponent(host));
    } on FormatException {
      return false;
    } on ArgumentError {
      return false;
    }
  }

  static void _checkPlatform() {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      throw UnsupportedError('FlutterDeviceAppsIos only supports iOS.');
    }
  }

  static Future<bool> _invoke(String method, [String? argument]) async =>
      await _channel.invokeMethod<bool>(method, argument) ?? false;
}
