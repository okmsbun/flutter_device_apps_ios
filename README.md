# flutter_device_apps_ios

A Flutter plugin that opens a universal link in its associated iOS app and reports whether it opened.

Requires iOS 13+, Flutter 3.44+, and Dart 3.12+. Supports Swift Package Manager and CocoaPods.

## Usage

```dart
import 'package:flutter_device_apps_ios/flutter_device_apps_ios.dart';

Future<bool> openSharedLink(Uri link) => FlutterDeviceAppsIos.openApp(link);
```

Call this after Flutter initializes. Pass the target app's HTTP or HTTPS
universal link. The result is `false` when iOS cannot open it in an app.
Browser fallback is disabled.

[Flutter Device Apps](https://github.com/okmsbun/flutter_device_apps)
