# flutter_device_apps_ios

<p align="center">
<a href="https://pub.dev/packages/flutter_device_apps_ios"><img src="https://img.shields.io/pub/v/flutter_device_apps_ios.svg?color=0175C2" alt="Pub"></a>
<a href="https://pub.dev/packages/flutter_device_apps_ios/score"><img src="https://img.shields.io/pub/points/flutter_device_apps_ios" alt="flutter_device_apps_ios Pub points"></a>
<a href="https://github.com/okmsbun/flutter_device_apps"><img src="https://img.shields.io/github/stars/okmsbun/flutter_device_apps.svg?style=flat&logo=github&colorB=deeppink&label=stars" alt="GitHub stars for flutter_device_apps"></a>
<a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/license-MIT-purple.svg" alt="License: MIT"></a>
<a href="https://pub.dev/packages/flutter_device_apps"><img src="https://img.shields.io/badge/Main%20Package-orange.svg" alt="Main Package"></a>
</p>

A Flutter plugin to open other iOS apps by URL, App Store pages, App Store
reviews, and Settings.

## Requirements

Requires iOS 13+, Xcode 16.3+, Flutter 3.44+, and Dart 3.12+. Your Flutter SDK
can require a newer iOS version. Swift Package Manager and CocoaPods are supported.

[API reference](https://pub.dev/documentation/flutter_device_apps_ios/latest/flutter_device_apps_ios/)
· [Example app](example/)

## Main package

`flutter_device_apps` provides a single entry point for the Android, iOS, macOS,
and Linux packages and uses this plugin on iOS. [Main package](https://pub.dev/packages/flutter_device_apps) · [Main package README](https://github.com/okmsbun/flutter_device_apps#readme)

## Usage

Add the iOS package to your Flutter app.

```sh
flutter pub add flutter_device_apps_ios
```

```dart
import 'package:flutter_device_apps_ios/flutter_device_apps_ios.dart';
```

Every method returns `true` when iOS opens the destination and `false` when it
cannot.

### Open another app

```dart
// Universal Link
await FlutterDeviceAppsIos.openApp(Uri.parse('https://maps.apple.com/?q=Istanbul'));

// Custom URL scheme
await FlutterDeviceAppsIos.openApp(Uri.parse('mailto:hello@example.com'));
```

HTTP(S) URLs open only as Universal Links, so the target app must support the
link. There is no browser fallback. [Associated domains](https://developer.apple.com/documentation/xcode/supporting-associated-domains)

Several apps can register the same custom scheme, and iOS chooses which one
opens. Prefer Universal Links when the target app supports them.
[Custom URL schemes](https://developer.apple.com/documentation/xcode/defining-a-custom-url-scheme-for-your-app)

### Open the App Store

```dart
await FlutterDeviceAppsIos.openAppStore(appStoreId: '310633997');

await FlutterDeviceAppsIos.openAppStoreReview(appStoreId: '310633997');
```

The ID is the number after `id` in an App Store link. Call `openAppStoreReview()`
from a button, such as "Rate this app". The result does not tell you whether the
user submitted a review. [Requesting App Store reviews](https://developer.apple.com/documentation/storekit/requesting-app-store-reviews)

### Open Settings

```dart
await FlutterDeviceAppsIos.openAppSettings();
```

| Method | Opens | Requires |
| --- | --- | --- |
| `openAppSettings()` | Your app's Settings page | iOS 13+ |
| `openNotificationSettings()` | Your app's notification settings | iOS 16+ |
| `openDefaultApplicationsSettings()` | The Default Apps settings | iOS 18.3+ |

Each method returns `false` on earlier iOS versions. Default app options vary by
region and eligibility. [Default apps](https://developer.apple.com/documentation/updates/defaultapps)

## Errors

| Error | Cause |
| --- | --- |
| `ArgumentError` | The URL or App Store ID is invalid. |
| `UnsupportedError` | The method was called on a platform other than iOS. |
| `PlatformException` | The native call failed. |

## iOS limitations

iOS has no general public API to list installed apps, read their details or
icons, or watch installs and removals. A successful `openApp()` call does not
prove that a specific app is installed.

This package has no `canOpenUrl()` method, because `canOpenURL(_:)` returns `false`
for schemes missing from `LSApplicationQueriesSchemes`, even when an app can open
them. Call `openApp()` and check the result.
[canOpenURL documentation](https://developer.apple.com/documentation/uikit/uiapplication/canopenurl%28_%3A%29)

## Community Standards

[Issues](https://github.com/okmsbun/flutter_device_apps_ios/issues) · [Contributing](CONTRIBUTING.md) · [Code of Conduct](CODE_OF_CONDUCT.md) · [Security Policy](SECURITY.md)

## License

[MIT](LICENSE) © 2026 okmsbun
