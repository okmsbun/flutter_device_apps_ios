# Contributing

Report bugs and feature requests in [Issues](https://github.com/okmsbun/flutter_device_apps_ios/issues).
For bugs, include the package version and steps to reproduce. Use the
[security policy](SECURITY.md) for vulnerabilities.

Open pull requests against `develop`. Describe the change and the checks you ran.

```sh
flutter pub get
dart format .
flutter analyze
flutter test
```

Run the native channel tests from `example/` on an iOS simulator or device.

```sh
flutter test integration_test -d <device-id>
```
