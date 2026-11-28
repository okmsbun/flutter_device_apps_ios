# flutter_device_apps_ios

A Flutter plugin for opening Universal Links, custom URL schemes, App Store pages,
and Settings destinations through public UIKit APIs. Each operation reports the
result of the iOS open request.

## Requirements

- Flutter 3.44 or later and Dart 3.12 or later.
- Xcode 16.3 or later, with an iOS SDK that exposes the Default Apps Settings URL.
- The plugin deployment target is iOS 13.0 in Swift Package Manager and CocoaPods.
  The host app must also meet its Flutter SDK's minimum iOS version. For example,
  Flutter 3.50 requires iOS 15 or later.

## Installation

Add the dependency to your app's `pubspec.yaml`:

```yaml
dependencies:
  flutter_device_apps_ios: ^1.0.0
```

Run `flutter pub get` and rebuild the iOS app to register the native plugin.

## API reference

| Method | Minimum iOS version | Destination |
| --- | --- | --- |
| `openApp(Uri url)` | 13.0 | HTTP(S) Universal Link or custom URL scheme |
| `openAppStore({required String appStoreId})` | 13.0 | App Store product page |
| `openAppSettings()` | 13.0 | Host app's Settings page |
| `openNotificationSettings()` | 16.0 | Host app's notification Settings |
| `openDefaultApplicationsSettings()` | 18.3 | Global Default Apps settings panel |

All methods return `Future<bool>`.

```dart
import 'package:flutter_device_apps_ios/flutter_device_apps_ios.dart';

Future<bool> openUniversalLink() => FlutterDeviceAppsIos.openApp(
  Uri.parse('https://maps.apple.com/?ll=41.0082,28.9784'),
);

Future<bool> openCustomUrl() => FlutterDeviceAppsIos.openApp(
  Uri.parse('maps://?ll=41.0082,28.9784'),
);

Future<bool> openStorePage() =>
    FlutterDeviceAppsIos.openAppStore(appStoreId: '915056765');

Future<bool> openAppSettings() => FlutterDeviceAppsIos.openAppSettings();
Future<bool> openNotifications() =>
    FlutterDeviceAppsIos.openNotificationSettings();
Future<bool> openDefaultApps() =>
    FlutterDeviceAppsIos.openDefaultApplicationsSettings();
```

### App URLs

For HTTP and HTTPS, provide a valid host. The target app needs the Associated
Domains entitlement, and the website needs a matching `apple-app-site-association`
file and path rules. The plugin sets `universalLinksOnly`, which disables
browser fallback. See [Apple's Associated Domains documentation](https://developer.apple.com/documentation/xcode/supporting-associated-domains).

For a custom URL scheme, use a URL documented by the target app. iOS selects
the handler using standard URL routing. The plugin makes the open request
directly, so the calling app does not need an `LSApplicationQueriesSchemes`
entry for it. A successful request reports that iOS opened the URL and cannot
be used to confirm installation of a specific app.

### App Store and Settings

Pass the numeric App Store ID, such as `915056765`, without the leading `id`.
The plugin opens `https://apps.apple.com/app/id915056765` through UIKit.

Settings methods use Apple's public UIKit constants. Notification Settings
returns `false` before iOS 16.0 and has no fallback to general app Settings.
Default Apps Settings returns `false` before iOS 18.3 and opens the global panel.
The user chooses the default app in Settings. Available options depend on iOS version,
region, and Apple's eligibility requirements. See [Apple's Default Apps documentation](https://developer.apple.com/documentation/updates/defaultapps).

### Results and errors

- `true` means UIKit reported that it opened the destination.
- `false` means iOS could not open it, the Settings API is unavailable on that
  iOS version, or the native channel returned no result.
- Invalid arguments throw `ArgumentError`. Parsing a malformed string with
  `Uri.parse` can throw `FormatException` before the plugin is called.
- Calling any API outside iOS throws `UnsupportedError`. Native channel errors
  propagate as `PlatformException`.

## iOS limitations

iOS has no general public API to list all installed applications, read arbitrary
app metadata, retrieve arbitrary app icons, check or launch arbitrary apps by
bundle ID, or monitor app installation and removal.

## Example

The [example app](example/) exposes all six actions and displays the returned
Boolean. Its README describes how to run it on an iPhone and how to run the
native MethodChannel integration tests.
