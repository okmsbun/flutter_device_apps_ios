import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('flutter_device_apps_ios/methods');

  testWidgets('the native channel rejects invalid arguments', (_) async {
    final invalidCalls = <(String, Object?)>[
      ('openApp', null),
      ('openApp', '/relative/path'),
      ('openApp', 'https:///path'),
      ('openApp', 'https://example.com/%zz'),
      ('openApp', 'https://bad%2Fhost.example'),
      ('openApp', 'http://example.com:65536'),
      ('openAppStore', 915056765),
      ('openAppStore', '915056765/'),
      ('openAppStoreReview', 915056765),
      ('openAppStoreReview', '915056765?'),
      ('openAppSettings', 'unexpected'),
      ('openNotificationSettings', 'unexpected'),
      ('openDefaultApplicationsSettings', 'unexpected'),
    ];

    for (final (method, argument) in invalidCalls) {
      await expectLater(
        channel.invokeMethod<bool>(method, argument),
        throwsA(isA<PlatformException>().having((e) => e.code, 'code', 'ARG')),
      );
    }
  });

  testWidgets('the native channel reports an unknown method', (_) async {
    await expectLater(
      channel.invokeMethod<bool>('unknownMethod'),
      throwsA(isA<MissingPluginException>()),
    );
  });
}
