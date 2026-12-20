# flutter_device_apps_ios example

Run the example from this directory with `flutter pub get` followed by
`flutter run -d <device-id>`. On an iPhone, set your development team in
Runner → Signing & Capabilities and use a bundle identifier you can sign.

Use the editable inputs and return to the example after opening a destination
to see the Boolean result.

| Example button | Behavior |
| --- | --- |
| **Open Universal Link** | Calls `openApp` with an HTTP or HTTPS Universal Link. The default HTTPS URL targets Apple Maps. |
| **Open email link (mailto:)** | Calls `openApp` with a documented `mailto:` URL and opens the system's configured email handler. |
| **Open App Store page** | Calls `openAppStore` with the entered numeric ID. |
| **Write an App Store review** | Calls `openAppStoreReview` with the entered numeric ID. |
| **Open app Settings** | Calls `openAppSettings` for the example app. |
| **Open notification Settings** | Calls `openNotificationSettings` on iOS 16.0 or later. |
| **Open Default Apps Settings** | Calls `openDefaultApplicationsSettings` on iOS 18.3 or later. Options vary by region and eligibility. |

If the notification Settings page is unavailable, tap **Request notification
permission** and respond to the system prompt before trying again. This button
uses a channel defined in the example app.

Run the native MethodChannel integration tests on an iOS simulator or device:

```sh
flutter test integration_test -d <device-id>
```

The integration tests exercise native argument validation and unknown-method
dispatch. Verify successful external opens and the displayed Boolean manually.
