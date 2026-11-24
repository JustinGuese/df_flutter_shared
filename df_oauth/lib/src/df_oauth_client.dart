import 'dart:async';

import 'package:dio/dio.dart';

import 'df_oauth_exception.dart';
import 'df_oauth_provider_config.dart';
import 'df_oauth_tokens.dart';

/// Domain-agnostic OAuth2 HTTP client for exchanging authorization codes and
/// refreshing access tokens.
///
/// Features:
/// - Injectable Dio instance for testing
/// - Single-flight refresh per key (deduplicating concurrent refresh calls)
/// - Typed [DfOAuthInvalidGrantException] on `invalid_grant`
/// - Preserves previous refresh token if the response omits a new one
/// - Strictly avoids logging raw tokens
class DfOAuthClient {
  final Dio _dio;
  final Map<String, Future<DfOAuthTokens>> _inFlightRefreshes = {};

  DfOAuthClient({Dio? dio}) : _dio = dio ?? Dio();

  /// Exchanges an authorization code and PKCE [codeVerifier] for tokens.
  Future<DfOAuthTokens> exchangeCode({
    required DfOAuthProviderConfig config,
    required String code,
    required String codeVerifier,
    String? redirectUri,
  }) async {
    final body = <String, String>{
      'grant_type': 'authorization_code',
      'client_id': config.clientId,
      if (config.clientSecret != null && config.clientSecret!.isNotEmpty)
        'client_secret': config.clientSecret!,
      'code': code,
      'code_verifier': codeVerifier,
      'redirect_uri': redirectUri ?? config.redirectUri,
    };

    try {
      final response = await _dio.post<dynamic>(
        config.tokenEndpoint,
        data: body,
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          responseType: ResponseType.json,
        ),
      );

      final data = _ensureMap(response.data);
      return _parseTokens(data, fallbackRefreshToken: null);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  /// Refreshes an access token using [refreshToken].
  ///
  /// Concurrent calls sharing the same [flightKey] (or default
  /// `${config.clientId}:$refreshToken`) will await the same in-flight future.
  /// If the authorization server does not return a new refresh token,
  /// the existing [refreshToken] is preserved in the resulting [DfOAuthTokens].
  Future<DfOAuthTokens> refresh({
    required DfOAuthProviderConfig config,
    required String refreshToken,
    String? flightKey,
  }) {
    final key = flightKey ?? '${config.clientId}:$refreshToken';

    final existing = _inFlightRefreshes[key];
    if (existing != null) {
      return existing;
    }

    final future = _performRefresh(config: config, refreshToken: refreshToken);
    _inFlightRefreshes[key] = future;

    return future.whenComplete(() {
      _inFlightRefreshes.remove(key);
    });
  }

  Future<DfOAuthTokens> _performRefresh({
    required DfOAuthProviderConfig config,
    required String refreshToken,
  }) async {
    final body = <String, String>{
      'grant_type': 'refresh_token',
      'client_id': config.clientId,
      if (config.clientSecret != null && config.clientSecret!.isNotEmpty)
        'client_secret': config.clientSecret!,
      'refresh_token': refreshToken,
    };

    try {
      final response = await _dio.post<dynamic>(
        config.tokenEndpoint,
        data: body,
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          responseType: ResponseType.json,
        ),
      );

      final data = _ensureMap(response.data);
      return _parseTokens(data, fallbackRefreshToken: refreshToken);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  DfOAuthTokens _parseTokens(
    Map<String, dynamic> data, {
    String? fallbackRefreshToken,
  }) {
    final accessToken = data['access_token'] as String?;
    if (accessToken == null || accessToken.isEmpty) {
      throw const DfOAuthException('Token response did not contain an access_token');
    }

    // Preserve the old refresh token if the server omitted a new one
    final newRefreshToken = data['refresh_token'] as String?;
    final effectiveRefreshToken =
        (newRefreshToken != null && newRefreshToken.isNotEmpty)
            ? newRefreshToken
            : fallbackRefreshToken;

    final expiresIn = data['expires_in'];
    final seconds = expiresIn is int
        ? expiresIn
        : (expiresIn is num ? expiresIn.toInt() : 3600);
    final expiresAt = DateTime.now().toUtc().add(Duration(seconds: seconds));

    return DfOAuthTokens(
      accessToken: accessToken,
      refreshToken: effectiveRefreshToken,
      expiresAt: expiresAt,
      idToken: data['id_token'] as String?,
      tokenType: data['token_type'] as String?,
      scope: data['scope'] as String?,
    );
  }

  Map<String, dynamic> _ensureMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    } else if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw const DfOAuthException('Unexpected non-JSON response from token endpoint');
  }

  DfOAuthException _mapDioError(DioException e) {
    final responseData = e.response?.data;
    String? error;
    String? errorDescription;

    if (responseData is Map) {
      error = responseData['error']?.toString();
      errorDescription = responseData['error_description']?.toString();
    }

    final statusCode = e.response?.statusCode;

    if (error == 'invalid_grant' ||
        (errorDescription != null &&
            errorDescription.toLowerCase().contains('invalid_grant'))) {
      return DfOAuthInvalidGrantException(
        errorDescription ?? 'Invalid grant: refresh token expired or revoked.',
        error: error,
        errorDescription: errorDescription,
        statusCode: statusCode,
      );
    }

    return DfOAuthException(
      errorDescription ?? e.message ?? 'OAuth HTTP request failed.',
      error: error,
      errorDescription: errorDescription,
      statusCode: statusCode,
    );
  }
}
