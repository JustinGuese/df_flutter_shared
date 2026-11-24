import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'df_reminder.dart';

/// Configuration for platform-specific notification initialization and defaults.
///
/// Provides default values for Windows (AUMID, GUID, app name), Linux,
/// Android, and Darwin (iOS/macOS).
@immutable
class DfNotificationConfig {
  const DfNotificationConfig({
    this.windowsAppName = 'App',
    this.windowsAppUserModelId = 'com.datafortress.app',
    this.windowsGuid = '3213ec97-ef31-411a-ab53-be3ff12f27dd',
    this.windowsIconPath,
    this.linuxDefaultActionName = 'Open',
    this.linuxDefaultIcon,
    this.androidDefaultIcon = '@mipmap/ic_launcher',
    this.darwinRequestAlertPermission = false,
    this.darwinRequestBadgePermission = false,
    this.darwinRequestSoundPermission = false,
    this.defaultChannel = DfNotificationChannel.defaultChannel,
  });

  /// The application name displayed in Windows notification toasts.
  final String windowsAppName;

  /// The unique Application User Model ID (AUMID) identifying the Windows app.
  final String windowsAppUserModelId;

  /// The GUID identifying the Windows notification activation callback.
  final String windowsGuid;

  /// Optional path to the notification icon on Windows.
  final String? windowsIconPath;

  /// The name of the default action triggered when clicking a Linux notification.
  final String linuxDefaultActionName;

  /// Optional default icon for Linux notifications.
  final LinuxNotificationIcon? linuxDefaultIcon;

  /// Default notification icon resource for Android.
  final String androidDefaultIcon;

  /// Whether to request alert permission upon macOS/iOS initialization.
  final bool darwinRequestAlertPermission;

  /// Whether to request badge permission upon macOS/iOS initialization.
  final bool darwinRequestBadgePermission;

  /// Whether to request sound permission upon macOS/iOS initialization.
  final bool darwinRequestSoundPermission;

  /// Default notification channel.
  final DfNotificationChannel defaultChannel;

  /// Returns a copy of this config with the given fields replaced.
  DfNotificationConfig copyWith({
    String? windowsAppName,
    String? windowsAppUserModelId,
    String? windowsGuid,
    String? windowsIconPath,
    String? linuxDefaultActionName,
    LinuxNotificationIcon? linuxDefaultIcon,
    String? androidDefaultIcon,
    bool? darwinRequestAlertPermission,
    bool? darwinRequestBadgePermission,
    bool? darwinRequestSoundPermission,
    DfNotificationChannel? defaultChannel,
  }) {
    return DfNotificationConfig(
      windowsAppName: windowsAppName ?? this.windowsAppName,
      windowsAppUserModelId:
          windowsAppUserModelId ?? this.windowsAppUserModelId,
      windowsGuid: windowsGuid ?? this.windowsGuid,
      windowsIconPath: windowsIconPath ?? this.windowsIconPath,
      linuxDefaultActionName:
          linuxDefaultActionName ?? this.linuxDefaultActionName,
      linuxDefaultIcon: linuxDefaultIcon ?? this.linuxDefaultIcon,
      androidDefaultIcon: androidDefaultIcon ?? this.androidDefaultIcon,
      darwinRequestAlertPermission:
          darwinRequestAlertPermission ?? this.darwinRequestAlertPermission,
      darwinRequestBadgePermission:
          darwinRequestBadgePermission ?? this.darwinRequestBadgePermission,
      darwinRequestSoundPermission:
          darwinRequestSoundPermission ?? this.darwinRequestSoundPermission,
      defaultChannel: defaultChannel ?? this.defaultChannel,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DfNotificationConfig &&
          other.windowsAppName == windowsAppName &&
          other.windowsAppUserModelId == windowsAppUserModelId &&
          other.windowsGuid == windowsGuid &&
          other.windowsIconPath == windowsIconPath &&
          other.linuxDefaultActionName == linuxDefaultActionName &&
          other.linuxDefaultIcon == linuxDefaultIcon &&
          other.androidDefaultIcon == androidDefaultIcon &&
          other.darwinRequestAlertPermission == darwinRequestAlertPermission &&
          other.darwinRequestBadgePermission == darwinRequestBadgePermission &&
          other.darwinRequestSoundPermission == darwinRequestSoundPermission &&
          other.defaultChannel == defaultChannel);

  @override
  int get hashCode => Object.hash(
        windowsAppName,
        windowsAppUserModelId,
        windowsGuid,
        windowsIconPath,
        linuxDefaultActionName,
        linuxDefaultIcon,
        androidDefaultIcon,
        darwinRequestAlertPermission,
        darwinRequestBadgePermission,
        darwinRequestSoundPermission,
        defaultChannel,
      );

  @override
  String toString() =>
      'DfNotificationConfig(windowsAppName: $windowsAppName, '
      'windowsAppUserModelId: $windowsAppUserModelId, windowsGuid: $windowsGuid)';
}
