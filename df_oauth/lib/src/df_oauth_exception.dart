/// Base exception for all OAuth-related operations in `df_oauth`.
class DfOAuthException implements Exception {
  final String message;
  final String? error;
  final String? errorDescription;
  final int? statusCode;

  const DfOAuthException(
    this.message, {
    this.error,
    this.errorDescription,
    this.statusCode,
  });

  @override
  String toString() {
    if (error != null) {
      return 'DfOAuthException: $message ($error: $errorDescription)';
    }
    return 'DfOAuthException: $message';
  }
}

/// Thrown when the authorization server returns an `invalid_grant` error
/// (e.g. refresh token is expired, revoked, or invalidated).
class DfOAuthInvalidGrantException extends DfOAuthException {
  const DfOAuthInvalidGrantException(
    super.message, {
    super.error = 'invalid_grant',
    super.errorDescription,
    super.statusCode,
  });

  @override
  String toString() => 'DfOAuthInvalidGrantException: $message';
}

/// Thrown when the user cancels the OAuth sign-in flow.
class DfOAuthCancelledException extends DfOAuthException {
  const DfOAuthCancelledException([
    super.message = 'Sign-in was cancelled by the user.',
  ]) : super(error: 'cancelled');

  @override
  String toString() => 'DfOAuthCancelledException: $message';
}

/// Thrown when the OAuth state parameter in a callback is missing or does
/// not match the expected state generated for the request.
class DfOAuthStateException extends DfOAuthException {
  const DfOAuthStateException([
    super.message = 'OAuth state mismatch or missing state parameter.',
  ]) : super(error: 'state_mismatch');

  @override
  String toString() => 'DfOAuthStateException: $message';
}

/// Thrown when the authorization or loopback server times out waiting
/// for a callback response.
class DfOAuthTimeoutException extends DfOAuthException {
  const DfOAuthTimeoutException([
    super.message = 'OAuth authorization timed out.',
  ]) : super(error: 'timeout');

  @override
  String toString() => 'DfOAuthTimeoutException: $message';
}
