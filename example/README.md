# flutter_device_apps_ios example

Run the example from this directory with `flutter pub get` followed by
`flutter run -d <device-id>`. On an iPhone, set your development team in
Runner → Signing & Capabilities and use a bundle identifier you can sign.

The app provides editable URLs and an editable App Store ID. Try each button,
then return to the example to see the Boolean. Use a real iPhone for App Store
and Settings behavior. The default links target Apple Maps. If a link returns
`false`, try a URL you know the target app handles on your iPhone.

Notification Settings requires iOS 16.0 or later. If the example has no
notification Settings page yet, tap **Request notification permission** and
respond to the system prompt before trying again.
The global Default Apps panel requires iOS 18.3 or later. Its options vary by
iOS version, region, and eligibility.

Run the native MethodChannel integration tests on an iOS simulator or device:

```sh
flutter test integration_test -d <device-id>
```

The integration tests exercise native argument validation and unknown-method
dispatch. Verify successful external opens and the displayed Boolean manually.
