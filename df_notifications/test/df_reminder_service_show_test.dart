import 'package:df_notifications/df_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _ExtendingService extends DfReminderService {
  _ExtendingService() : super.base();

  @override
  Future<void> init() async {}
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> schedule(DfReminder reminder) async {}
  @override
  Future<void> cancel(int id) async {}
  @override
  Future<void> cancelMany(Iterable<int> ids) async {}
  @override
  String? consumePendingPayload() => null;
}

class _RecordingService extends DfReminderService {
  _RecordingService() : super.base();

  final List<({int id, String title, String body, DfNotificationChannel channel, String? payload})> shown = [];

  @override
  Future<void> init() async {}
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> schedule(DfReminder reminder) async {}
  @override
  Future<void> cancel(int id) async {}
  @override
  Future<void> cancelMany(Iterable<int> ids) async {}
  @override
  String? consumePendingPayload() => null;

  @override
  Future<void> show(
    int id,
    String title,
    String body, {
    DfNotificationChannel channel = DfNotificationChannel.defaultChannel,
    String? payload,
  }) async {
    shown.add((id: id, title: title, body: body, channel: channel, payload: payload));
  }
}

void main() {
  group('DfReminderService.show contract', () {
    test('default show() is non-abstract and does not throw', () async {
      final service = _ExtendingService();
      // Calling show on a service that didn't override it executes the default no-op
      await expectLater(
        service.show(1, 'Test Title', 'Test Body', payload: 'test_payload'),
        completes,
      );
    });

    test('showDetails extension delegates to show', () async {
      final service = _RecordingService();
      await service.showDetails(
        id: 42,
        title: 'New Mail',
        body: 'From Alice: Hello',
        payload: 'msg:42',
      );

      expect(service.shown.length, 1);
      final record = service.shown.first;
      expect(record.id, 42);
      expect(record.title, 'New Mail');
      expect(record.body, 'From Alice: Hello');
      expect(record.channel.id, DfNotificationChannel.defaultChannel.id);
      expect(record.payload, 'msg:42');
    });

    test('showReminder extension extracts properties and delegates to show', () async {
      final service = _RecordingService();
      const customChannel = DfNotificationChannel(
        id: 'mail_channel',
        name: 'Mail',
      );
      final reminder = DfReminder(
        id: 99,
        title: 'Digest',
        body: '3 new messages',
        scheduledAt: DateTime(2026, 1, 1),
        channel: customChannel,
        payload: 'digest_all',
      );

      await service.showReminder(reminder);

      expect(service.shown.length, 1);
      final record = service.shown.first;
      expect(record.id, 99);
      expect(record.title, 'Digest');
      expect(record.body, '3 new messages');
      expect(record.channel.id, 'mail_channel');
      expect(record.payload, 'digest_all');
    });

    test('Riverpod providers supply config and service', () {
      final container = ProviderContainer(
        overrides: [
          dfNotificationConfigProvider.overrideWithValue(
            const DfNotificationConfig(
              windowsAppName: 'Custom App',
              windowsAppUserModelId: 'com.example.custom',
              windowsGuid: '11111111-2222-3333-4444-555555555555',
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final config = container.read(dfNotificationConfigProvider);
      expect(config.windowsAppName, 'Custom App');
      expect(config.windowsAppUserModelId, 'com.example.custom');

      final service = container.read(dfReminderServiceProvider);
      expect(service, isNotNull);
    });
  });
}
