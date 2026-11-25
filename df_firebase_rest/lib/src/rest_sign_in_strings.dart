import 'package:flutter/foundation.dart';

import 'exceptions.dart';

/// User-facing copy for the [DfRestSignInSheet] modal.
///
/// English defaults are provided. All placeholders use `{placeholder}` syntax
/// and are substituted via [fill].
@immutable
class DfRestSignInStrings {
  const DfRestSignInStrings({
    this.title = 'Sign In',
    this.createAccountTitle = 'Create Account',
    this.subtitle = 'Enter your email and password to continue.',
    this.createAccountSubtitle =
        'Enter an email and choose a password to get started.',
    this.emailLabel = 'Email',
    this.emailHint = 'name@example.com',
    this.passwordLabel = 'Password',
    this.passwordHint = '••••••••',
    this.signInButton = 'Sign In',
    this.createAccountButton = 'Create Account',
    this.switchToCreateAccountButton = "Don't have an account? Create one",
    this.switchToSignInButton = 'Already have an account? Sign in',
    this.cancelButton = 'Cancel',
    this.emailRequiredError = 'Please enter your email.',
    this.emailInvalidError = 'Please enter a valid email address.',
    this.passwordRequiredError = 'Please enter your password.',
    this.passwordTooShortError = 'Password must be at least 6 characters.',
    this.errorInvalidPassword = 'Incorrect password. Please try again.',
    this.errorInvalidCredentials = 'Invalid email or password.',
    this.errorEmailNotFound = 'No account found with this email address.',
    this.errorEmailExists = 'An account with this email already exists.',
    this.errorWeakPassword =
        'Password is too weak. Please choose a stronger password.',
    this.errorUserDisabled = 'This account has been disabled.',
    this.errorTooManyAttempts =
        'Too many unsuccessful attempts. Please try again later.',
    this.errorNetwork =
        'Network error. Please check your internet connection.',
    this.errorOperationNotAllowed =
        'Email/password sign-in is not enabled.',
    this.errorUnknown = 'An unexpected error occurred. Please try again.',
  });

  /// German strings.
  const DfRestSignInStrings.de({
    this.title = 'Anmelden',
    this.createAccountTitle = 'Konto erstellen',
    this.subtitle =
        'Gib deine E-Mail-Adresse und dein Passwort ein, um fortzufahren.',
    this.createAccountSubtitle =
        'Gib eine E-Mail-Adresse und ein Passwort ein, um zu beginnen.',
    this.emailLabel = 'E-Mail',
    this.emailHint = 'name@beispiel.de',
    this.passwordLabel = 'Passwort',
    this.passwordHint = '••••••••',
    this.signInButton = 'Anmelden',
    this.createAccountButton = 'Konto erstellen',
    this.switchToCreateAccountButton =
        'Noch kein Konto? Jetzt erstellen',
    this.switchToSignInButton = 'Bereits ein Konto? Anmelden',
    this.cancelButton = 'Abbrechen',
    this.emailRequiredError = 'Bitte gib deine E-Mail-Adresse ein.',
    this.emailInvalidError =
        'Bitte gib eine gültige E-Mail-Adresse ein.',
    this.passwordRequiredError = 'Bitte gib dein Passwort ein.',
    this.passwordTooShortError =
        'Das Passwort muss mindestens 6 Zeichen lang sein.',
    this.errorInvalidPassword =
        'Falsches Passwort. Bitte versuche es erneut.',
    this.errorInvalidCredentials =
        'Ungültige E-Mail-Adresse oder falsches Passwort.',
    this.errorEmailNotFound =
        'Kein Konto mit dieser E-Mail-Adresse gefunden.',
    this.errorEmailExists =
        'Ein Konto mit dieser E-Mail-Adresse existiert bereits.',
    this.errorWeakPassword =
        'Das Passwort ist zu schwach. Bitte wähle ein stärkeres Passwort.',
    this.errorUserDisabled = 'Dieses Konto wurde deaktiviert.',
    this.errorTooManyAttempts =
        'Zu viele Fehlversuche. Bitte versuche es später erneut.',
    this.errorNetwork =
        'Netzwerkfehler. Bitte überprüfe deine Internetverbindung.',
    this.errorOperationNotAllowed =
        'E-Mail/Passwort-Anmeldung ist nicht aktiviert.',
    this.errorUnknown =
        'Ein unerwarteter Fehler ist aufgetreten. Bitte versuche es erneut.',
  });

  final String title;
  final String createAccountTitle;
  final String subtitle;
  final String createAccountSubtitle;
  final String emailLabel;
  final String emailHint;
  final String passwordLabel;
  final String passwordHint;
  final String signInButton;
  final String createAccountButton;
  final String switchToCreateAccountButton;
  final String switchToSignInButton;
  final String cancelButton;
  final String emailRequiredError;
  final String emailInvalidError;
  final String passwordRequiredError;
  final String passwordTooShortError;
  final String errorInvalidPassword;
  final String errorInvalidCredentials;
  final String errorEmailNotFound;
  final String errorEmailExists;
  final String errorWeakPassword;
  final String errorUserDisabled;
  final String errorTooManyAttempts;
  final String errorNetwork;
  final String errorOperationNotAllowed;
  final String errorUnknown;

  /// Replaces `{placeholder}` tokens in [template] with entries in [values].
  static String fill(String template, Map<String, Object?> values) {
    var result = template;
    for (final entry in values.entries) {
      result = result.replaceAll('{${entry.key}}', '${entry.value}');
    }
    return result;
  }

  /// Maps a Firebase Auth REST error [code] to a user-facing string.
  String mapErrorCode(String code) {
    final cleanCode = code.split(' :').first.trim().toUpperCase();
    switch (cleanCode) {
      case 'INVALID_PASSWORD':
        return errorInvalidPassword;
      case 'INVALID_LOGIN_CREDENTIALS':
        return errorInvalidCredentials;
      case 'EMAIL_NOT_FOUND':
        return errorEmailNotFound;
      case 'EMAIL_EXISTS':
        return errorEmailExists;
      case 'WEAK_PASSWORD':
        return errorWeakPassword;
      case 'USER_DISABLED':
        return errorUserDisabled;
      case 'TOO_MANY_ATTEMPTS_TRY_LATER':
        return errorTooManyAttempts;
      case 'OPERATION_NOT_ALLOWED':
        return errorOperationNotAllowed;
      case 'NETWORK_ERROR':
        return errorNetwork;
      default:
        return errorUnknown;
    }
  }

  /// Maps any caught [error] to a user-facing error message.
  String errorMessage(Object error) {
    if (error is FirebaseRestAuthException) {
      return mapErrorCode(error.code);
    }
    final str = error.toString().toLowerCase();
    if (str.contains('network') ||
        str.contains('socket') ||
        str.contains('connection') ||
        str.contains('clientexception')) {
      return errorNetwork;
    }
    return errorUnknown;
  }

  DfRestSignInStrings copyWith({
    String? title,
    String? createAccountTitle,
    String? subtitle,
    String? createAccountSubtitle,
    String? emailLabel,
    String? emailHint,
    String? passwordLabel,
    String? passwordHint,
    String? signInButton,
    String? createAccountButton,
    String? switchToCreateAccountButton,
    String? switchToSignInButton,
    String? cancelButton,
    String? emailRequiredError,
    String? emailInvalidError,
    String? passwordRequiredError,
    String? passwordTooShortError,
    String? errorInvalidPassword,
    String? errorInvalidCredentials,
    String? errorEmailNotFound,
    String? errorEmailExists,
    String? errorWeakPassword,
    String? errorUserDisabled,
    String? errorTooManyAttempts,
    String? errorNetwork,
    String? errorOperationNotAllowed,
    String? errorUnknown,
  }) {
    return DfRestSignInStrings(
      title: title ?? this.title,
      createAccountTitle: createAccountTitle ?? this.createAccountTitle,
      subtitle: subtitle ?? this.subtitle,
      createAccountSubtitle:
          createAccountSubtitle ?? this.createAccountSubtitle,
      emailLabel: emailLabel ?? this.emailLabel,
      emailHint: emailHint ?? this.emailHint,
      passwordLabel: passwordLabel ?? this.passwordLabel,
      passwordHint: passwordHint ?? this.passwordHint,
      signInButton: signInButton ?? this.signInButton,
      createAccountButton: createAccountButton ?? this.createAccountButton,
      switchToCreateAccountButton:
          switchToCreateAccountButton ?? this.switchToCreateAccountButton,
      switchToSignInButton: switchToSignInButton ?? this.switchToSignInButton,
      cancelButton: cancelButton ?? this.cancelButton,
      emailRequiredError: emailRequiredError ?? this.emailRequiredError,
      emailInvalidError: emailInvalidError ?? this.emailInvalidError,
      passwordRequiredError:
          passwordRequiredError ?? this.passwordRequiredError,
      passwordTooShortError:
          passwordTooShortError ?? this.passwordTooShortError,
      errorInvalidPassword: errorInvalidPassword ?? this.errorInvalidPassword,
      errorInvalidCredentials:
          errorInvalidCredentials ?? this.errorInvalidCredentials,
      errorEmailNotFound: errorEmailNotFound ?? this.errorEmailNotFound,
      errorEmailExists: errorEmailExists ?? this.errorEmailExists,
      errorWeakPassword: errorWeakPassword ?? this.errorWeakPassword,
      errorUserDisabled: errorUserDisabled ?? this.errorUserDisabled,
      errorTooManyAttempts: errorTooManyAttempts ?? this.errorTooManyAttempts,
      errorNetwork: errorNetwork ?? this.errorNetwork,
      errorOperationNotAllowed:
          errorOperationNotAllowed ?? this.errorOperationNotAllowed,
      errorUnknown: errorUnknown ?? this.errorUnknown,
    );
  }
}
