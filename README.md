# flutter_device_apps_ios

A Flutter plugin for opening Universal Links, non-HTTP URLs, App Store pages, and
Settings destinations through public UIKit APIs. Each operation reports the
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
| `openApp(Uri url)` | 13.0 | HTTP(S) Universal Link or non-HTTP URL |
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

Future<bool> openEmailLink() => FlutterDeviceAppsIos.openApp(
  Uri.parse('mailto:demo@example.com?subject=Device%20Apps%20example'),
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

The example uses `mailto:`, a system-registered non-HTTP scheme. iOS routes
it to the configured email handler. `openApp` also accepts application-defined
custom URL schemes. Multiple apps can register the same custom scheme, and
iOS does not guarantee which app will handle it. A successful open does not
prove that a particular app is installed. Prefer Universal Links when
available. [Apple’s URL scheme documentation](https://developer.apple.com/documentation/xcode/defining-a-custom-url-scheme-for-your-app)

The plugin intentionally omits `canOpenAppUrl()`. UIKit’s `canOpenURL(_:)`
can report `false` for an undeclared scheme even when a handler exists, and
its Universal Link result cannot establish that an associated app is installed.
UIKit’s `open(_:options:completionHandler:)` can attempt the open without an
`LSApplicationQueriesSchemes` entry. The plugin returns the outcome of that
attempt. [Apple’s canOpenURL documentation](https://developer.apple.com/documentation/uikit/uiapplication/canopenurl%28_%3A%29?language=swift)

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

The [example app](example/) demonstrates all five public APIs with six
actions, including an HTTPS Universal Link and a `mailto:` link for `openApp`.
It displays the Boolean returned by each action. The example also includes a
**Request notification permission** action for preparing the host app's
notification Settings page. That action belongs to the example app.

## CI/CD

Pull requests to `develop` run formatting, static analysis, Dart and example
tests on Ubuntu, and native integration tests on one macOS runner. The
runner starts one iPhone Simulator before project setup and reuses it for
sequential Swift Package Manager and CocoaPods tests. Both paths share one
Flutter setup and use separate project build directories. The integration
tests build their own apps, so no standalone build is needed.

A new commit cancels obsolete validation runs for the same pull request.

The branch check and publish dry-run run on pull requests to `main`. Configure
the branch check as required on `main` to enforce the `develop` → `main` flow.

A push to `main` checks the exact package version on pub.dev. The publish job
runs for an unpublished version, performs a dry-run, and uses GitHub OIDC to
request a Google Cloud ID token for pub.dev. Configure
`PUBDEV_WORKLOAD_IDENTITY_PROVIDER` and `PUBDEV_SERVICE_ACCOUNT` with a
Google Cloud Workload Identity provider that trusts this repository's `main`
branch and a service account authorized to publish this package on pub.dev.
