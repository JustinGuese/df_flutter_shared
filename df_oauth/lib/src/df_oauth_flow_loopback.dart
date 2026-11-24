import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:url_launcher/url_launcher.dart';

import 'df_oauth_client.dart';
import 'df_oauth_exception.dart';
import 'df_oauth_flow.dart';
import 'df_oauth_pkce.dart';
import 'df_oauth_provider_config.dart';
import 'df_oauth_strings.dart';
import 'df_oauth_tokens.dart';

/// Signature for launching a URL in the user's browser.
typedef DfUrlLauncher = Future<bool> Function(Uri uri);

/// Signature for binding an [HttpServer], defaults to [HttpServer.bind].
typedef DfHttpServerBinder = Future<HttpServer> Function(
  dynamic address,
  int port,
);

/// Desktop OAuth2 authorization flow (Windows & Linux) using an ephemeral loopback HTTP server.
///
/// Security characteristics:
/// - Strictly binds only to IPv4 loopback (`127.0.0.1`), never external interfaces.
/// - Generates cryptographic state and verifies exact match on the callback.
/// - RFC 7636 PKCE S256 code challenge and verifier.
/// - Closes the loopback server immediately after the first callback or timeout.
/// - Returns user-friendly status HTML to the browser via [DfOAuthStrings].
class DfOAuthLoopbackFlow implements DfOAuthFlow {
  final DfOAuthClient _client;
  final DfOAuthStrings _strings;
  final DfUrlLauncher _launchUrl;
  final DfHttpServerBinder _serverBinder;
  final Duration timeout;

  DfOAuthLoopbackFlow({
    DfOAuthClient? client,
    DfOAuthStrings? strings,
    DfUrlLauncher? launchUrlFn,
    DfHttpServerBinder? serverBinder,
    this.timeout = const Duration(minutes: 3),
  })  : _client = client ?? DfOAuthClient(),
        _strings = strings ?? const DfOAuthStrings(),
        _launchUrl = launchUrlFn ?? _defaultLaunchUrl,
        _serverBinder = serverBinder ?? HttpServer.bind;

  static Future<bool> _defaultLaunchUrl(Uri uri) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Future<DfOAuthTokens> authorize(DfOAuthProviderConfig config) async {
    // 1. Strictly bind loopback IPv4 (127.0.0.1) on an ephemeral port.
    final server = await _serverBinder(InternetAddress.loopbackIPv4, 0);
    final port = server.port;

    // 2. Resolve loopback redirect URI with the dynamic port.
    final redirectUri = _resolveLoopbackRedirectUri(config.redirectUri, port);

    // 3. Generate PKCE verifier and S256 challenge.
    final codeVerifier = DfOAuthPkce.generateCodeVerifier();
    final codeChallenge = DfOAuthPkce.generateCodeChallenge(codeVerifier);

    // 4. Generate cryptographically secure state.
    final expectedState = _generateSecureState();

    final completer = Completer<DfOAuthTokens>();
    var serverClosed = false;

    Future<void> closeServer() async {
      if (!serverClosed) {
        serverClosed = true;
        await server.close(force: true);
      }
    }

    // 5. Setup timeout timer.
    final timer = Timer(timeout, () async {
      await closeServer();
      if (!completer.isCompleted) {
        completer.completeError(
          DfOAuthTimeoutException(_strings.timeoutMessage),
        );
      }
    });

    // 6. Handle single callback request.
    server.listen(
      (HttpRequest request) async {
        // Enforce one callback: stop accepting further requests immediately.
        timer.cancel();

        final query = request.uri.queryParameters;
        final receivedState = query['state'];
        final error = query['error'];
        final errorDesc = query['error_description'];
        final code = query['code'];

        // State verification
        if (receivedState == null ||
            receivedState.isEmpty ||
            receivedState != expectedState) {
          await _sendResponse(
            request,
            statusCode: HttpStatus.badRequest,
            html: _strings.renderLoopbackHtml(
              success: false,
              title: _strings.loopbackErrorTitle,
              message: receivedState == null || receivedState.isEmpty
                  ? _strings.missingStateMessage
                  : _strings.stateMismatchMessage,
            ),
          );
          await closeServer();
          if (!completer.isCompleted) {
            completer.completeError(
              DfOAuthStateException(
                receivedState == null || receivedState.isEmpty
                    ? _strings.missingStateMessage
                    : _strings.stateMismatchMessage,
              ),
            );
          }
          return;
        }

        // Provider error or user cancellation
        if (error != null) {
          final isCancelled =
              error == 'access_denied' || error.toLowerCase().contains('cancel');
          await _sendResponse(
            request,
            statusCode: isCancelled ? HttpStatus.ok : HttpStatus.badRequest,
            html: _strings.renderLoopbackHtml(
              success: false,
              title: isCancelled ? 'Sign-in Cancelled' : _strings.loopbackErrorTitle,
              message: errorDesc ?? _strings.userCancelledMessage,
            ),
          );
          await closeServer();
          if (!completer.isCompleted) {
            if (isCancelled) {
              completer.completeError(
                DfOAuthCancelledException(
                  errorDesc ?? _strings.userCancelledMessage,
                ),
              );
            } else {
              completer.completeError(
                DfOAuthException(
                  errorDesc ?? error,
                  error: error,
                  errorDescription: errorDesc,
                ),
              );
            }
          }
          return;
        }

        // Missing code
        if (code == null || code.isEmpty) {
          await _sendResponse(
            request,
            statusCode: HttpStatus.badRequest,
            html: _strings.renderLoopbackHtml(
              success: false,
              title: _strings.loopbackErrorTitle,
              message: _strings.missingCodeMessage,
            ),
          );
          await closeServer();
          if (!completer.isCompleted) {
            completer.completeError(
              DfOAuthException(_strings.missingCodeMessage),
            );
          }
          return;
        }

        // Success callback
        await _sendResponse(
          request,
          statusCode: HttpStatus.ok,
          html: _strings.renderLoopbackHtml(
            success: true,
            title: _strings.loopbackSuccessTitle,
            message: _strings.loopbackSuccessMessage,
          ),
        );
        await closeServer();

        // Exchange code for tokens
        try {
          final tokens = await _client.exchangeCode(
            config: config,
            code: code,
            codeVerifier: codeVerifier,
            redirectUri: redirectUri,
          );
          if (!completer.isCompleted) {
            completer.complete(tokens);
          }
        } catch (e, st) {
          if (!completer.isCompleted) {
            completer.completeError(e, st);
          }
        }
      },
      onError: (Object error, StackTrace st) async {
        timer.cancel();
        await closeServer();
        if (!completer.isCompleted) {
          completer.completeError(
            DfOAuthException('Loopback server error: $error'),
            st,
          );
        }
      },
    );

    // 7. Construct authorization URL with PKCE parameters.
    final authUri = _buildAuthorizationUri(
      config: config,
      redirectUri: redirectUri,
      state: expectedState,
      codeChallenge: codeChallenge,
    );

    // 8. Launch system browser.
    try {
      final launched = await _launchUrl(authUri);
      if (!launched) {
        timer.cancel();
        await closeServer();
        if (!completer.isCompleted) {
          completer.completeError(
            const DfOAuthException('Failed to launch system browser for OAuth sign-in.'),
          );
        }
      }
    } catch (e, st) {
      timer.cancel();
      await closeServer();
      if (!completer.isCompleted) {
        completer.completeError(
          DfOAuthException('Could not launch system browser: $e'),
          st,
        );
      }
    }

    return completer.future;
  }

  String _resolveLoopbackRedirectUri(String baseRedirectUri, int port) {
    if (baseRedirectUri.contains('{port}')) {
      return baseRedirectUri.replaceAll('{port}', port.toString());
    }

    final parsed = Uri.tryParse(baseRedirectUri);
    if (parsed != null &&
        (parsed.host == '127.0.0.1' || parsed.host == 'localhost')) {
      return parsed.replace(port: port).toString();
    }

    // Fallback: standard loopback URI with ephemeral port
    return 'http://127.0.0.1:$port/';
  }

  Uri _buildAuthorizationUri({
    required DfOAuthProviderConfig config,
    required String redirectUri,
    required String state,
    required String codeChallenge,
  }) {
    final baseUri = Uri.parse(config.authorizationEndpoint);
    final params = Map<String, String>.from(baseUri.queryParameters)
      ..addAll({
        'response_type': 'code',
        'client_id': config.clientId,
        'redirect_uri': redirectUri,
        'scope': config.scopes.join(' '),
        'state': state,
        'code_challenge': codeChallenge,
        'code_challenge_method': 'S256',
        ...?config.additionalParameters,
      });

    return baseUri.replace(queryParameters: params);
  }

  String _generateSecureState() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  Future<void> _sendResponse(
    HttpRequest request, {
    required int statusCode,
    required String html,
  }) async {
    request.response.statusCode = statusCode;
    request.response.headers.contentType = ContentType.html;
    request.response.headers.set(
      HttpHeaders.cacheControlHeader,
      'no-store, no-cache, must-revalidate',
    );
    request.response.write(html);
    await request.response.close();
  }
}
