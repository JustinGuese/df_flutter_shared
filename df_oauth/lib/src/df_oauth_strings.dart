/// User-facing and loopback HTML strings with English defaults for OAuth flows.
class DfOAuthStrings {
  const DfOAuthStrings({
    this.loopbackSuccessTitle = 'Sign-in Successful',
    this.loopbackSuccessMessage = 'You can close this window and return to the application.',
    this.loopbackErrorTitle = 'Sign-in Failed',
    this.loopbackErrorMessage = 'An error occurred during sign-in. You may close this window.',
    this.userCancelledMessage = 'Sign-in was cancelled by the user.',
    this.timeoutMessage = 'Sign-in timed out. Please try again.',
    this.stateMismatchMessage = 'Sign-in state mismatch. The response did not match the initial request.',
    this.missingStateMessage = 'Missing OAuth state parameter in callback.',
    this.missingCodeMessage = 'Missing authorization code in OAuth callback.',
    this.invalidGrantMessage = 'Authentication session expired or revoked. Please sign in again.',
  });

  final String loopbackSuccessTitle;
  final String loopbackSuccessMessage;
  final String loopbackErrorTitle;
  final String loopbackErrorMessage;
  final String userCancelledMessage;
  final String timeoutMessage;
  final String stateMismatchMessage;
  final String missingStateMessage;
  final String missingCodeMessage;
  final String invalidGrantMessage;

  /// Renders a clean, accessible HTML page for the desktop loopback callback.
  String renderLoopbackHtml({
    required bool success,
    String? title,
    String? message,
  }) {
    final effectiveTitle = title ?? (success ? loopbackSuccessTitle : loopbackErrorTitle);
    final effectiveMessage = message ?? (success ? loopbackSuccessMessage : loopbackErrorMessage);
    final color = success ? '#10b981' : '#ef4444';
    final icon = success ? '&#10003;' : '&#10005;';

    return '''<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$effectiveTitle</title>
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
      display: flex;
      justify-content: center;
      align-items: center;
      min-height: 100vh;
      margin: 0;
      background: #f8fafc;
      color: #0f172a;
    }
    .card {
      background: #ffffff;
      padding: 2.5rem;
      border-radius: 12px;
      box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -2px rgba(0, 0, 0, 0.1);
      text-align: center;
      max-width: 400px;
      margin: 1rem;
    }
    .indicator {
      width: 48px;
      height: 48px;
      margin: 0 auto 1.25rem;
      border-radius: 50%;
      background: $color;
      display: flex;
      align-items: center;
      justify-content: center;
      color: white;
      font-size: 24px;
      font-weight: bold;
    }
    h1 {
      font-size: 1.25rem;
      font-weight: 600;
      margin: 0 0 0.5rem;
    }
    p {
      color: #64748b;
      font-size: 0.95rem;
      margin: 0;
      line-height: 1.5;
    }
  </style>
</head>
<body>
  <div class="card">
    <div class="indicator">$icon</div>
    <h1>$effectiveTitle</h1>
    <p>$effectiveMessage</p>
  </div>
</body>
</html>''';
  }
}
