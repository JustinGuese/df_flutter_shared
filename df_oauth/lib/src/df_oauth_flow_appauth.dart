import 'package:flutter/services.dart';
import 'package:flutter_appauth/flutter_appauth.dart';

import 'df_oauth_exception.dart';
import 'df_oauth_flow.dart';
import 'df_oauth_provider_config.dart';
import 'df_oauth_strings.dart';
import 'df_oauth_tokens.dart';

/// Mobile and macOS OAuth2 authorization flow using `flutter_appauth`.
///
/// Uses the system browser sheet (ASWebAuthenticationSession on iOS/macOS,
/// Custom Tabs on Android) with PKCE.
class DfOAuthAppAuthFlow implements DfOAuthFlow {
  final FlutterAppAuth _appAuth;
  final DfOAuthStrings _strings;

  DfOAuthAppAuthFlow({
    FlutterAppAuth? appAuth,
    DfOAuthStrings? strings,
  })  : _appAuth = appAuth ?? const FlutterAppAuth(),
        _strings = strings ?? const DfOAuthStrings();

  @override
  Future<DfOAuthTokens> authorize(DfOAuthProviderConfig config) async {
    try {
      final request = AuthorizationTokenRequest(
        config.clientId,
        config.redirectUri,
        clientSecret: config.clientSecret,
        serviceConfiguration: AuthorizationServiceConfiguration(
          authorizationEndpoint: config.authorizationEndpoint,
          tokenEndpoint: config.tokenEndpoint,
        ),
        scopes: config.scopes,
        additionalParameters: config.additionalParameters,
      );

      final response = await _appAuth.authorizeAndExchangeCode(request);

      final accessToken = response.accessToken;
      if (accessToken == null || accessToken.isEmpty) {
        throw const DfOAuthException('AppAuth did not return an access token.');
      }

      final expiresAt = response.accessTokenExpirationDateTime?.toUtc() ??
          DateTime.now().toUtc().add(const Duration(hours: 1));

      return DfOAuthTokens(
        accessToken: accessToken,
        refreshToken: response.refreshToken,
        expiresAt: expiresAt,
        idToken: response.idToken,
        tokenType: response.tokenType,
        scope: response.scopes?.join(' '),
      );
    } on PlatformException catch (e) {
      if (_isUserCancellation(e)) {
        throw DfOAuthCancelledException(_strings.userCancelledMessage);
      }
      throw DfOAuthException(
        e.message ?? 'AppAuth authorization failed',
        error: e.code,
        errorDescription: e.details?.toString(),
      );
    }
  }

  bool _isUserCancellation(PlatformException e) {
    final code = e.code.toLowerCase();
    final message = (e.message ?? '').toLowerCase();
    final details = (e.details ?? '').toString().toLowerCase();

    return code.contains('cancel') ||
        code.contains('dismiss') ||
        message.contains('cancel') ||
        message.contains('dismiss') ||
        message.contains('user_cancelled') ||
        details.contains('cancel') ||
        details.contains('dismiss');
  }
}
