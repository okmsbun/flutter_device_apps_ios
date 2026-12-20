import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_device_apps_ios/flutter_device_apps_ios.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('flutter_device_apps_ios/methods');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];
  bool? nativeResult;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    nativeResult = true;
    calls.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return nativeResult;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  for (final value in [
    'http://example.com/path',
    'https://example.com/path?name=a%20b',
    'https://bücher.de',
    'http://[::1]:8080/path',
    'example://resource?query=encoded%20value',
    'example:resource',
    'example://',
  ]) {
    test('openApp sends the serialized URI for $value', () async {
      final uri = Uri.parse(value);

      expect(await FlutterDeviceAppsIos.openApp(uri), isTrue);
      expect(calls.single.method, 'openApp');
      expect(calls.single.arguments, uri.toString());
    });
  }

  for (final value in [
    '',
    '/relative/path',
    '//example.com/path',
    'http:path',
    'https:///path',
    'http://',
    'https://bad%20host.example',
    'https://bad%00host.example',
    'https://bad%2Fhost.example',
    'https://bad%3Ahost.example',
    'https://%FFexample.com',
    'http://example.com:65536',
  ]) {
    test('openApp rejects an invalid URI: "$value"', () async {
      await expectLater(
        FlutterDeviceAppsIos.openApp(Uri.parse(value)),
        throwsArgumentError,
      );
      expect(calls, isEmpty);
    });
  }

  for (final value in ['', 'id123', '123 ', '123\n', '１２３', '-1', '1/2']) {
    test(
      'App Store methods reject an invalid ID: ${value.runes.toList()}',
      () async {
        await expectLater(
          FlutterDeviceAppsIos.openAppStore(appStoreId: value),
          throwsArgumentError,
        );
        await expectLater(
          FlutterDeviceAppsIos.openAppStoreReview(appStoreId: value),
          throwsArgumentError,
        );
        expect(calls, isEmpty);
      },
    );
  }

  final methods = <String, (Future<bool> Function(), String?)>{
    'openApp': (
      () => FlutterDeviceAppsIos.openApp(Uri.parse('example:resource')),
      'example:resource',
    ),
    'openAppStore': (
      () => FlutterDeviceAppsIos.openAppStore(appStoreId: '000915056765'),
      '000915056765',
    ),
    'openAppStoreReview': (
      () => FlutterDeviceAppsIos.openAppStoreReview(appStoreId: '915056765'),
      '915056765',
    ),
    'openAppSettings': (FlutterDeviceAppsIos.openAppSettings, null),
    'openNotificationSettings': (
      FlutterDeviceAppsIos.openNotificationSettings,
      null,
    ),
    'openDefaultApplicationsSettings': (
      FlutterDeviceAppsIos.openDefaultApplicationsSettings,
      null,
    ),
  };

  for (final entry in methods.entries) {
    final (invoke, argument) = entry.value;
    for (final result in [true, false, null]) {
      test('${entry.key} handles native result $result', () async {
        nativeResult = result;

        expect(await invoke(), result ?? false);
        expect(calls.single.method, entry.key);
        expect(calls.single.arguments, argument);
      });
    }

    test('${entry.key} propagates native errors', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'ARG');
      });

      await expectLater(
        invoke(),
        throwsA(isA<PlatformException>().having((e) => e.code, 'code', 'ARG')),
      );
    });

    test('${entry.key} rejects non-iOS platforms before channel use', () async {
      for (final platform in TargetPlatform.values) {
        if (platform == TargetPlatform.iOS) continue;
        debugDefaultTargetPlatformOverride = platform;

        await expectLater(invoke(), throwsUnsupportedError);
      }
      expect(calls, isEmpty);
    });
  }
}
