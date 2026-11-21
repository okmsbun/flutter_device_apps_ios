import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Opens universal links in their associated iOS apps.
abstract final class FlutterDeviceAppsIos {
  static const _channel = MethodChannel('flutter_device_apps_ios/methods');

  /// Opens [universalLink] in its associated app and returns whether it opened.
  ///
  /// An unavailable handler returns false with no browser fallback.
  /// A URL without an HTTP(S) scheme and host throws [ArgumentError].
  static Future<bool> openApp(Uri universalLink) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      throw UnsupportedError('FlutterDeviceAppsIos only supports iOS.');
    }
    if ((!universalLink.isScheme('http') && !universalLink.isScheme('https')) ||
        universalLink.host.isEmpty) {
      throw ArgumentError.value(
        universalLink,
        'universalLink',
        'Expected an HTTP(S) URL with a host',
      );
    }

    return await _channel.invokeMethod<bool>(
          'openApp',
          universalLink.toString(),
        ) ??
        false;
  }
}
