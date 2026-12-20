// The example uses Flutter’s bundled Cupertino widgets to avoid a UI dependency.
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_device_apps_ios/flutter_device_apps_ios.dart';

void main() => runApp(const DeviceAppsExample());

class DeviceAppsExample extends StatelessWidget {
  const DeviceAppsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(home: _DeviceAppsPage());
  }
}

class _DeviceAppsPage extends StatefulWidget {
  const _DeviceAppsPage();

  @override
  State<_DeviceAppsPage> createState() => _DeviceAppsPageState();
}

class _DeviceAppsPageState extends State<_DeviceAppsPage> {
  static const _notificationChannel = MethodChannel(
    'flutter_device_apps_ios_example/notifications',
  );

  final _universalLink = TextEditingController(
    text: 'https://maps.apple.com/?ll=41.0082,28.9784',
  );
  final _customUrl = TextEditingController(
    text: 'mailto:demo@example.com?subject=Device%20Apps%20example',
  );
  final _appStoreId = TextEditingController(text: '915056765');

  String _status = 'Choose an action.';
  bool _opening = false;

  @override
  void dispose() {
    _universalLink.dispose();
    _customUrl.dispose();
    _appStoreId.dispose();
    super.dispose();
  }

  Future<void> _run(String action, Future<bool> Function() open) async {
    setState(() {
      _opening = true;
      _status = '$action: opening…';
    });

    String status;
    try {
      status = '$action: ${await open()}';
    } on FormatException catch (error) {
      status = '$action: ${error.message}';
    } on ArgumentError catch (error) {
      status = '$action: ${error.message}';
    } on PlatformException catch (error) {
      status = '$action: ${error.message ?? error.code}';
    } on UnsupportedError catch (error) {
      status = '$action: ${error.message}';
    }

    if (!mounted) return;
    setState(() {
      _status = status;
      _opening = false;
    });
  }

  Widget _button(String label, Future<bool> Function() open) {
    return CupertinoButton(
      onPressed: _opening ? null : () => _run(label, open),
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('iOS Device Apps'),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              _status,
              style: CupertinoTheme.of(context).textTheme.navTitleTextStyle,
              semanticsLabel: 'Result: $_status',
            ),
            const SizedBox(height: 16),
            const ExcludeSemantics(child: Text('Universal Link')),
            Semantics(
              label: 'Universal Link',
              child: CupertinoTextField(
                controller: _universalLink,
                keyboardType: TextInputType.url,
              ),
            ),
            _button('Open Universal Link', () {
              return FlutterDeviceAppsIos.openApp(
                Uri.parse(_universalLink.text),
              );
            }),
            const ExcludeSemantics(child: Text('Custom URL scheme')),
            Semantics(
              label: 'Custom URL scheme',
              child: CupertinoTextField(
                controller: _customUrl,
                keyboardType: TextInputType.url,
              ),
            ),
            _button('Open email link (mailto:)', () {
              return FlutterDeviceAppsIos.openApp(Uri.parse(_customUrl.text));
            }),
            const ExcludeSemantics(child: Text('App Store ID')),
            Semantics(
              label: 'App Store ID',
              child: CupertinoTextField(
                controller: _appStoreId,
                keyboardType: TextInputType.number,
              ),
            ),
            _button('Open App Store page', () {
              return FlutterDeviceAppsIos.openAppStore(
                appStoreId: _appStoreId.text,
              );
            }),
            _button('Write an App Store review', () {
              return FlutterDeviceAppsIos.openAppStoreReview(
                appStoreId: _appStoreId.text,
              );
            }),
            const SizedBox(height: 16),
            _button('Open app Settings', FlutterDeviceAppsIos.openAppSettings),
            _button('Request notification permission', () async {
              return await _notificationChannel.invokeMethod<bool>(
                    'requestPermission',
                  ) ??
                  false;
            }),
            _button(
              'Open notification Settings',
              FlutterDeviceAppsIos.openNotificationSettings,
            ),
            _button(
              'Open Default Apps Settings',
              FlutterDeviceAppsIos.openDefaultApplicationsSettings,
            ),
          ],
        ),
      ),
    );
  }
}
