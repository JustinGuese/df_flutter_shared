import 'package:flutter/foundation.dart';
import 'package:flutter_appauth/flutter_appauth.dart';

import 'df_oauth_client.dart';
import 'df_oauth_flow_appauth.dart';
import 'df_oauth_flow_loopback.dart';
import 'df_oauth_provider_config.dart';
import 'df_oauth_strings.dart';
import 'df_oauth_tokens.dart';

/// Interactive OAuth2 authorization flow contract.
abstract class DfOAuthFlow {
  /// Initiates interactive authorization, prompts the user to grant access,
  /// and exchanges the authorization code for [DfOAuthTokens].
  Future<DfOAuthTokens> authorize(DfOAuthProviderConfig config);

  /// Creates a platform-appropriate [DfOAuthFlow] instance:
  /// - Windows and Linux: [DfOAuthLoopbackFlow] (ephemeral 127.0.0.1 HTTP server)
  /// - iOS, Android, and macOS: [DfOAuthAppAuthFlow] (flutter_appauth)
  factory DfOAuthFlow.forPlatform({
    DfOAuthClient? client,
    FlutterAppAuth? appAuth,
    DfOAuthStrings? strings,
    DfUrlLauncher? launchUrlFn,
    Duration timeout = const Duration(minutes: 3),
  }) {
    if (kIsWeb) {
      throw UnsupportedError('Web platform is not supported by DfOAuthFlow.');
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return DfOAuthLoopbackFlow(
          client: client,
          strings: strings,
          launchUrlFn: launchUrlFn,
          timeout: timeout,
        );
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.fuchsia:
        return DfOAuthAppAuthFlow(
          appAuth: appAuth,
          strings: strings,
        );
    }
  }
}
