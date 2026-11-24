import 'package:df_notifications/df_notifications.dart';
import 'package:df_notifications/src/df_reminder_service_native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  final List<MethodCall> calls = [];

  setUp(() {
    calls.clear();
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      calls.add(call);
      switch (call.method) {
        case 'initialize':
          return true;
        case 'getNotificationAppLaunchDetails':
          return <dynamic, dynamic>{
            'notificationLaunchedApp': false,
            'notificationResponse': null,
          };
        case 'requestNotificationsPermission':
        case 'requestPermissions':
          return true;
        case 'show':
        case 'zonedSchedule':
        case 'cancel':
        case 'cancelAll':
          return null;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('NativeReminderService', () {
    test('init() initializes settings without throwing', () async {
      final service = NativeReminderService(
        config: const DfNotificationConfig(
          windowsAppName: 'Test Windows',
          windowsAppUserModelId: 'com.datafortress.test',
          windowsGuid: '3213ec97-ef31-411a-ab53-be3ff12f27dd',
          linuxDefaultActionName: 'OpenEmail',
        ),
      );

      await expectLater(service.init(), completes);

      // Verify that initialize was invoked once
      final initCalls = calls.where((c) => c.method == 'initialize').toList();
      expect(initCalls.length, 1);
    });

    test('show() invokes plugin show with details and payload', () async {
      final service = NativeReminderService();
      await service.show(
        123,
        'Sender: Subject',
        'Email preview',
        payload: 'msg:123',
      );

      final showCalls = calls.where((c) => c.method == 'show').toList();
      expect(showCalls.length, 1);
      final showCall = showCalls.first;
      expect(showCall.arguments['id'], 123);
      expect(showCall.arguments['title'], 'Sender: Subject');
      expect(showCall.arguments['body'], 'Email preview');
      expect(showCall.arguments['payload'], 'msg:123');
      expect(showCall.arguments['platformSpecifics'], isNotNull);
    });

    test('cancel() and cancelMany() invoke cancel on the plugin', () async {
      final service = NativeReminderService();
      await service.cancel(10);
      await service.cancelMany([20, 30]);

      final cancelCalls = calls.where((c) => c.method == 'cancel').toList();
      expect(cancelCalls.length, 3);
      expect(cancelCalls[0].arguments['id'], 10);
      expect(cancelCalls[1].arguments['id'], 20);
      expect(cancelCalls[2].arguments['id'], 30);
    });

    test('requestPermission() delegates to platform implementation', () async {
      final service = NativeReminderService();
      final granted = await service.requestPermission();
      expect(granted, isTrue);
    });
  });
}
