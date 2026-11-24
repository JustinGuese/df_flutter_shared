import 'dart:io' show Platform;

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'df_notification_config.dart';
import 'df_reminder.dart';
import 'df_reminder_schedule.dart';
import 'df_reminder_service.dart';

DfReminderService createReminderService({DfNotificationConfig? config}) =>
    NativeReminderService(config: config);

/// A tap that happens while the process is already gone (app not just
/// backgrounded) delivers here. Must be a top-level/static function per
/// flutter_local_notifications' isolate contract — the actual routing is
/// handled in the foreground via [NativeReminderService._onTap] instead, so
/// this stays a no-op.
@pragma('vm:entry-point')
void _dfNotificationBackgroundTap(NotificationResponse response) {}

/// Native (iOS/Android/macOS/Linux/Windows) implementation using
/// flutter_local_notifications.
/// Reminders are scheduled at the OS level and fire even when the app is
/// closed.
class NativeReminderService implements DfReminderService {
  NativeReminderService({
    DfNotificationConfig? config,
    FlutterLocalNotificationsPlugin? plugin,
  })  : _config = config ?? const DfNotificationConfig(),
        _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  final DfNotificationConfig _config;
  bool _initialised = false;
  String? _pendingPayload;

  @override
  Future<void> init() async {
    if (_initialised) return;
    tzdata.initializeTimeZones();

    final isAndroid =
        Platform.isAndroid || defaultTargetPlatform == TargetPlatform.android;
    final isIOS = Platform.isIOS || defaultTargetPlatform == TargetPlatform.iOS;
    final isMacOS =
        Platform.isMacOS || defaultTargetPlatform == TargetPlatform.macOS;
    final isLinux =
        Platform.isLinux || defaultTargetPlatform == TargetPlatform.linux;
    final isWindows =
        Platform.isWindows || defaultTargetPlatform == TargetPlatform.windows;

    final androidInit = isAndroid
        ? AndroidInitializationSettings(_config.androidDefaultIcon)
        : null;
    final iosInit = isIOS
        ? DarwinInitializationSettings(
            requestAlertPermission: _config.darwinRequestAlertPermission,
            requestBadgePermission: _config.darwinRequestBadgePermission,
            requestSoundPermission: _config.darwinRequestSoundPermission,
          )
        : null;
    final macOSInit = isMacOS
        ? DarwinInitializationSettings(
            requestAlertPermission: _config.darwinRequestAlertPermission,
            requestBadgePermission: _config.darwinRequestBadgePermission,
            requestSoundPermission: _config.darwinRequestSoundPermission,
          )
        : null;
    final linuxInit = isLinux
        ? LinuxInitializationSettings(
            defaultActionName: _config.linuxDefaultActionName,
            defaultIcon: _config.linuxDefaultIcon,
          )
        : null;
    final windowsInit = isWindows
        ? WindowsInitializationSettings(
            appName: _config.windowsAppName,
            appUserModelId: _config.windowsAppUserModelId,
            guid: _config.windowsGuid,
            iconPath: _config.windowsIconPath,
          )
        : null;

    await _plugin.initialize(
      settings: InitializationSettings(
        android: androidInit,
        iOS: iosInit,
        macOS: macOSInit,
        linux: linuxInit,
        windows: windowsInit,
      ),
      onDidReceiveNotificationResponse: _onTap,
      onDidReceiveBackgroundNotificationResponse: _dfNotificationBackgroundTap,
    );

    // A tap that cold-launched the app doesn't go through the callback above
    // — it has to be read back explicitly once the plugin is initialised.
    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true) {
      _pendingPayload = launchDetails!.notificationResponse?.payload;
    }
    _initialised = true;
  }

  void _onTap(NotificationResponse response) {
    _pendingPayload = response.payload;
  }

  @override
  String? consumePendingPayload() {
    final payload = _pendingPayload;
    _pendingPayload = null;
    return payload;
  }

  @override
  Future<bool> requestPermission() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      final granted = await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }
    final macos = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    if (macos != null) {
      final granted = await macos.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }
    return true;
  }

  @override
  Future<void> show(
    int id,
    String title,
    String body, {
    DfNotificationChannel channel = DfNotificationChannel.defaultChannel,
    String? payload,
  }) async {
    await init();
    final details = NotificationDetails(
      android: _androidDetails(channel),
      iOS: const DarwinNotificationDetails(),
      macOS: const DarwinNotificationDetails(),
      linux: const LinuxNotificationDetails(),
      windows: const WindowsNotificationDetails(),
    );
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
  }

  @override
  Future<void> schedule(DfReminder reminder) async {
    await init();
    final fireAt = DfReminderSchedule.nextOccurrence(reminder, DateTime.now());
    if (fireAt == null) return;

    final details = NotificationDetails(
      android: _androidDetails(reminder.channel),
      iOS: const DarwinNotificationDetails(),
      macOS: const DarwinNotificationDetails(),
      linux: const LinuxNotificationDetails(),
      windows: const WindowsNotificationDetails(),
    );
    final when = tz.TZDateTime.from(fireAt, tz.local);

    Future<void> zoned(AndroidScheduleMode mode) => _plugin.zonedSchedule(
      id: reminder.id,
      title: reminder.title,
      body: reminder.body,
      scheduledDate: when,
      notificationDetails: details,
      androidScheduleMode: mode,
      matchDateTimeComponents: _matchComponents(reminder.repeat),
      payload: reminder.payload,
    );

    try {
      await zoned(AndroidScheduleMode.exactAllowWhileIdle);
    } on PlatformException catch (e) {
      // Android 12+ gates exact alarms behind a user-granted permission. A
      // reminder that fires a few minutes late beats one that never fires.
      if (e.code != 'exact_alarms_not_permitted') rethrow;
      await zoned(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }

  DateTimeComponents? _matchComponents(DfReminderRepeat repeat) {
    switch (repeat) {
      case DfReminderRepeat.none:
        return null;
      case DfReminderRepeat.daily:
        return DateTimeComponents.time;
      case DfReminderRepeat.weekly:
        return DateTimeComponents.dayOfWeekAndTime;
      case DfReminderRepeat.monthly:
        return DateTimeComponents.dayOfMonthAndTime;
    }
  }

  AndroidNotificationDetails _androidDetails(DfNotificationChannel channel) {
    return AndroidNotificationDetails(
      channel.id,
      channel.name,
      channelDescription: channel.description,
      importance: _importance(channel.importance),
      priority: _priority(channel.importance),
    );
  }

  Importance _importance(DfNotificationImportance importance) {
    switch (importance) {
      case DfNotificationImportance.low:
        return Importance.low;
      case DfNotificationImportance.defaultImportance:
        return Importance.defaultImportance;
      case DfNotificationImportance.high:
        return Importance.high;
    }
  }

  Priority _priority(DfNotificationImportance importance) {
    switch (importance) {
      case DfNotificationImportance.low:
        return Priority.low;
      case DfNotificationImportance.defaultImportance:
        return Priority.defaultPriority;
      case DfNotificationImportance.high:
        return Priority.high;
    }
  }

  @override
  Future<void> cancel(int id) async {
    await init();
    await _plugin.cancel(id: id);
  }

  @override
  Future<void> cancelMany(Iterable<int> ids) async {
    await init();
    for (final id in ids) {
      await _plugin.cancel(id: id);
    }
  }
}
