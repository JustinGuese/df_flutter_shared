import 'package:df_firebase_rest/df_firebase_rest.dart';
import 'package:df_theme/df_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class FakeFirebaseRestAuth implements FirebaseRestAuth {
  bool signInCalled = false;
  bool signUpCalled = false;
  String? lastEmail;
  String? lastPassword;
  Object? errorToThrow;
  FirebaseRestUser userToReturn = FakeFirebaseRestUser(
    uid: 'fake-uid-456',
    email: 'user@example.com',
  );

  @override
  FirebaseRestUser? currentUser;

  @override
  Stream<FirebaseRestUser?> get authStateChanges => Stream.value(currentUser);

  @override
  Future<FirebaseRestUser> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    lastEmail = email;
    lastPassword = password;
    if (errorToThrow != null) throw errorToThrow!;
    signInCalled = true;
    currentUser = userToReturn;
    return userToReturn;
  }

  @override
  Future<FirebaseRestUser> createUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    lastEmail = email;
    lastPassword = password;
    if (errorToThrow != null) throw errorToThrow!;
    signUpCalled = true;
    currentUser = userToReturn;
    return userToReturn;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeFirebaseRestUser implements FirebaseRestUser {
  @override
  final String uid;

  @override
  final String? email;

  FakeFirebaseRestUser({required this.uid, this.email});

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async => 'fake-token';
}

Widget buildTestWidget({
  required Widget child,
  required FirebaseRestAuth auth,
}) {
  return ProviderScope(
    overrides: [dfFirebaseRestAuthProvider.overrideWithValue(auth)],
    child: MaterialApp(
      theme: DfTheme.light(DfBrandPresets.dataFortress()),
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('DfRestSignInStrings', () {
    const s = DfRestSignInStrings();

    test('error mapping covers FirebaseRestAuthException error codes', () {
      expect(
        s.errorMessage(FirebaseRestAuthException('INVALID_PASSWORD')),
        s.errorInvalidPassword,
      );
      expect(
        s.errorMessage(FirebaseRestAuthException('INVALID_LOGIN_CREDENTIALS')),
        s.errorInvalidCredentials,
      );
      expect(
        s.errorMessage(FirebaseRestAuthException('EMAIL_NOT_FOUND')),
        s.errorEmailNotFound,
      );
      expect(
        s.errorMessage(FirebaseRestAuthException('EMAIL_EXISTS')),
        s.errorEmailExists,
      );
      expect(
        s.errorMessage(FirebaseRestAuthException('WEAK_PASSWORD : details')),
        s.errorWeakPassword,
      );
      expect(
        s.errorMessage(FirebaseRestAuthException('USER_DISABLED')),
        s.errorUserDisabled,
      );
      expect(
        s.errorMessage(FirebaseRestAuthException('TOO_MANY_ATTEMPTS_TRY_LATER')),
        s.errorTooManyAttempts,
      );
      expect(
        s.errorMessage(FirebaseRestAuthException('OPERATION_NOT_ALLOWED')),
        s.errorOperationNotAllowed,
      );
      expect(
        s.errorMessage(FirebaseRestAuthException('NETWORK_ERROR')),
        s.errorNetwork,
      );
      expect(
        s.errorMessage(FirebaseRestAuthException('SOME_UNKNOWN_CODE')),
        s.errorUnknown,
      );
    });

    test('errorMessage maps network exceptions to errorNetwork', () {
      expect(
        s.errorMessage(Exception('ClientException: Connection closed')),
        s.errorNetwork,
      );
      expect(
        s.errorMessage(Exception('SocketException: OS Error: Network unreachable')),
        s.errorNetwork,
      );
    });

    test('fill replaces placeholder tokens', () {
      final filled = DfRestSignInStrings.fill(
        'Welcome {name}! Code: {code}',
        {'name': 'Alice', 'code': 42},
      );
      expect(filled, 'Welcome Alice! Code: 42');
    });

    test('copyWith overrides specified fields', () {
      final custom = s.copyWith(title: 'Custom Title');
      expect(custom.title, 'Custom Title');
      expect(custom.subtitle, s.subtitle);
    });
  });

  group('DfRestSignInSheet', () {
    late FakeFirebaseRestAuth fakeAuth;
    const strings = DfRestSignInStrings();

    Finder sheetButton() => find.descendant(
          of: find.byType(DfRestSignInSheet),
          matching: find.byType(ElevatedButton),
        );

    setUp(() {
      fakeAuth = FakeFirebaseRestAuth();
    });

    testWidgets('shows validation errors when fields are empty', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          auth: fakeAuth,
          child: const DfRestSignInSheet(strings: strings),
        ),
      );

      await tester.tap(sheetButton());
      await tester.pumpAndSettle();

      expect(find.text(strings.emailRequiredError), findsOneWidget);
      expect(find.text(strings.passwordRequiredError), findsOneWidget);
      expect(fakeAuth.signInCalled, isFalse);
    });

    testWidgets('shows validation error for invalid email and short password', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          auth: fakeAuth,
          child: const DfRestSignInSheet(strings: strings),
        ),
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, strings.emailLabel),
        'invalidemail',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, strings.passwordLabel),
        '123',
      );

      await tester.tap(sheetButton());
      await tester.pumpAndSettle();

      expect(find.text(strings.emailInvalidError), findsOneWidget);
      expect(find.text(strings.passwordTooShortError), findsOneWidget);
      expect(fakeAuth.signInCalled, isFalse);
    });

    testWidgets('successful sign in calls onSignedIn and pops with user', (
      tester,
    ) async {
      bool onSignedInCalled = false;
      FirebaseRestUser? returnedUser;

      await tester.pumpWidget(
        buildTestWidget(
          auth: fakeAuth,
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                returnedUser = await DfRestSignInSheet.show(
                  context,
                  strings: strings,
                  onSignedIn: () => onSignedInCalled = true,
                );
              },
              child: const Text('Open Sheet'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.byType(DfRestSignInSheet), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, strings.emailLabel),
        'test@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, strings.passwordLabel),
        'secret123',
      );

      await tester.tap(sheetButton());
      await tester.pumpAndSettle();

      expect(fakeAuth.signInCalled, isTrue);
      expect(fakeAuth.lastEmail, 'test@example.com');
      expect(fakeAuth.lastPassword, 'secret123');
      expect(onSignedInCalled, isTrue);
      expect(returnedUser, isNotNull);
      expect(returnedUser!.uid, 'fake-uid-456');
      expect(find.byType(DfRestSignInSheet), findsNothing);
    });

    testWidgets('mode toggle switches between sign in and create account', (
      tester,
    ) async {
      bool onSignedInCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          auth: fakeAuth,
          child: DfRestSignInSheet(
            strings: strings,
            onSignedIn: () => onSignedInCalled = true,
          ),
        ),
      );

      expect(find.text(strings.createAccountSubtitle), findsNothing);

      // Switch to create account
      await tester.tap(find.text(strings.switchToCreateAccountButton));
      await tester.pumpAndSettle();

      expect(find.text(strings.createAccountSubtitle), findsOneWidget);
      expect(sheetButton(), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, strings.emailLabel),
        'newuser@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, strings.passwordLabel),
        'password123',
      );

      await tester.tap(sheetButton());
      await tester.pumpAndSettle();

      expect(fakeAuth.signUpCalled, isTrue);
      expect(fakeAuth.lastEmail, 'newuser@example.com');
      expect(onSignedInCalled, isTrue);
    });

    testWidgets('auth exception displays mapped error string on sheet', (
      tester,
    ) async {
      fakeAuth.errorToThrow = FirebaseRestAuthException('INVALID_PASSWORD');

      await tester.pumpWidget(
        buildTestWidget(
          auth: fakeAuth,
          child: const DfRestSignInSheet(strings: strings),
        ),
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, strings.emailLabel),
        'test@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, strings.passwordLabel),
        'wrongpassword',
      );

      await tester.tap(sheetButton());
      await tester.pumpAndSettle();

      expect(find.text(strings.errorInvalidPassword), findsOneWidget);
      expect(find.byType(DfRestSignInSheet), findsOneWidget); // Sheet stays open
    });
  });
}
