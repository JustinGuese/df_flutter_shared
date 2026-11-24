import 'package:df_notifications/df_notifications.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DfNotificationConfig', () {
    test('provides sensible defaults for all platforms', () {
      const config = DfNotificationConfig();

      expect(config.windowsAppName, 'App');
      expect(config.windowsAppUserModelId, 'com.datafortress.app');
      expect(config.windowsGuid, '3213ec97-ef31-411a-ab53-be3ff12f27dd');
      expect(config.windowsIconPath, isNull);
      expect(config.linuxDefaultActionName, 'Open');
      expect(config.linuxDefaultIcon, isNull);
      expect(config.androidDefaultIcon, '@mipmap/ic_launcher');
      expect(config.darwinRequestAlertPermission, isFalse);
      expect(config.darwinRequestBadgePermission, isFalse);
      expect(config.darwinRequestSoundPermission, isFalse);
      expect(config.defaultChannel.id, DfNotificationChannel.defaultChannel.id);
    });

    test('copyWith overrides specified fields and preserves others', () {
      const base = DfNotificationConfig();
      final updated = base.copyWith(
        windowsAppName: 'Data Fortress Mail',
        windowsAppUserModelId: 'com.datafortress.spamfilteringemailclient',
        windowsGuid: 'fixed-guid-1234',
        windowsIconPath: r'assets\icon.ico',
        linuxDefaultActionName: 'View',
        linuxDefaultIcon: FilePathLinuxIcon('/opt/app/icon.png'),
        androidDefaultIcon: '@drawable/custom_icon',
        darwinRequestAlertPermission: true,
        darwinRequestBadgePermission: true,
        darwinRequestSoundPermission: true,
        defaultChannel: const DfNotificationChannel(id: 'mail_new', name: 'Mail'),
      );

      expect(updated.windowsAppName, 'Data Fortress Mail');
      expect(updated.windowsAppUserModelId, 'com.datafortress.spamfilteringemailclient');
      expect(updated.windowsGuid, 'fixed-guid-1234');
      expect(updated.windowsIconPath, r'assets\icon.ico');
      expect(updated.linuxDefaultActionName, 'View');
      expect(updated.linuxDefaultIcon, isA<FilePathLinuxIcon>());
      expect(updated.androidDefaultIcon, '@drawable/custom_icon');
      expect(updated.darwinRequestAlertPermission, isTrue);
      expect(updated.darwinRequestBadgePermission, isTrue);
      expect(updated.darwinRequestSoundPermission, isTrue);
      expect(updated.defaultChannel.id, 'mail_new');
    });

    test('equality and hashCode are value-based', () {
      const config1 = DfNotificationConfig(windowsAppName: 'Test');
      const config2 = DfNotificationConfig(windowsAppName: 'Test');
      const config3 = DfNotificationConfig(windowsAppName: 'Other');

      expect(config1, equals(config2));
      expect(config1.hashCode, equals(config2.hashCode));
      expect(config1, isNot(equals(config3)));
    });

    test('toString includes critical Windows identifiers', () {
      const config = DfNotificationConfig();
      expect(config.toString(), contains('windowsAppName: App'));
      expect(config.toString(), contains('com.datafortress.app'));
      expect(config.toString(), contains('3213ec97-ef31-411a-ab53-be3ff12f27dd'));
    });
  });

  group('DfNotificationStrings', () {
    test('includes defaultActionName with English default', () {
      const strings = DfNotificationStrings();
      expect(strings.defaultActionName, 'Open');
    });

    test('German strings include translated defaultActionName', () {
      const strings = DfNotificationStrings.de();
      expect(strings.defaultActionName, 'Öffnen');
    });

    test('copyWith updates defaultActionName', () {
      const strings = DfNotificationStrings();
      final updated = strings.copyWith(defaultActionName: 'Details');
      expect(updated.defaultActionName, 'Details');
    });
  });
}
