import 'package:df_billing/df_billing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DfWebPurchaseLink.build', () {
    test('appends appUserId and handles trailing slashes cleanly', () {
      final u1 = DfWebPurchaseLink.build(
        baseLink: 'https://pay.rev.cat/prod_token',
        appUserId: 'user_123',
      );
      expect(u1.toString(), 'https://pay.rev.cat/prod_token/user_123');

      final u2 = DfWebPurchaseLink.build(
        baseLink: 'https://pay.rev.cat/prod_token/',
        appUserId: 'user_123',
      );
      expect(u2.toString(), 'https://pay.rev.cat/prod_token/user_123');

      final u3 = DfWebPurchaseLink.build(
        baseLink: 'https://pay.rev.cat/prod_token///',
        appUserId: 'user_123',
      );
      expect(u3.toString(), 'https://pay.rev.cat/prod_token/user_123');
    });

    test('percent-encodes appUserId with special characters', () {
      final uri = DfWebPurchaseLink.build(
        baseLink: 'https://pay.rev.cat/prod_token/',
        appUserId: 'user/with:special?chars#tag',
      );
      expect(uri.path, '/prod_token/user%2Fwith%3Aspecial%3Fchars%23tag');
    });

    test('percent-encodes email in query parameter', () {
      final uri = DfWebPurchaseLink.build(
        baseLink: 'https://pay.rev.cat/prod_token/',
        appUserId: 'user_123',
        email: 'user+test@example.com',
      );
      expect(
        uri.toString(),
        'https://pay.rev.cat/prod_token/user_123?email=user%2Btest%40example.com',
      );
      expect(uri.queryParameters['email'], 'user+test@example.com');
    });

    test('omits email when null, empty, or whitespace', () {
      for (final email in [null, '', '   ']) {
        final uri = DfWebPurchaseLink.build(
          baseLink: 'https://pay.rev.cat/prod_token/',
          appUserId: 'user_123',
          email: email,
        );
        expect(uri.queryParameters.containsKey('email'), isFalse);
      }
    });

    test('preserves existing query parameters on baseLink', () {
      final uri = DfWebPurchaseLink.build(
        baseLink: 'https://pay.rev.cat/prod_token/?locale=de',
        appUserId: 'user_123',
        email: 'user@example.com',
      );
      expect(uri.queryParameters['locale'], 'de');
      expect(uri.queryParameters['email'], 'user@example.com');
    });

    test('throws ArgumentError on empty baseLink or appUserId', () {
      expect(
        () => DfWebPurchaseLink.build(baseLink: '', appUserId: 'user_123'),
        throwsArgumentError,
      );
      expect(
        () => DfWebPurchaseLink.build(baseLink: '   ', appUserId: 'user_123'),
        throwsArgumentError,
      );
      expect(
        () => DfWebPurchaseLink.build(
          baseLink: 'https://pay.rev.cat/token',
          appUserId: '',
        ),
        throwsArgumentError,
      );
      expect(
        () => DfWebPurchaseLink.build(
          baseLink: 'https://pay.rev.cat/token',
          appUserId: '   ',
        ),
        throwsArgumentError,
      );
    });
  });

  group('DfWebPurchaseLink.open', () {
    test('refuses null or empty appUserId (authRequired) without launch', () async {
      for (final uid in [null, '', '   ']) {
        var launched = false;
        final res = await DfWebPurchaseLink.open(
          baseLink: 'https://pay.rev.cat/prod_token/',
          appUserId: uid,
          launcher: (url, {mode = LaunchMode.platformDefault}) async {
            launched = true;
            return true;
          },
        );
        expect(res.failure, DfCheckoutFailure.authRequired);
        expect(res.isSuccess, isFalse);
        expect(launched, isFalse);
      }
    });

    test('refuses null or empty baseLink (notConfigured) without launch', () async {
      for (final base in [null, '', '   ']) {
        var launched = false;
        final res = await DfWebPurchaseLink.open(
          baseLink: base,
          appUserId: 'user_123',
          launcher: (url, {mode = LaunchMode.platformDefault}) async {
            launched = true;
            return true;
          },
        );
        expect(res.failure, DfCheckoutFailure.notConfigured);
        expect(res.isSuccess, isFalse);
        expect(launched, isFalse);
      }
    });

    test('opens built link with externalApplication launch mode', () async {
      Uri? launchedUri;
      LaunchMode? launchMode;

      final result = await DfWebPurchaseLink.open(
        baseLink: 'https://pay.rev.cat/prod_token/',
        appUserId: 'user_123',
        email: 'user@example.com',
        launcher: (url, {mode = LaunchMode.platformDefault}) async {
          launchedUri = url;
          launchMode = mode;
          return true;
        },
      );

      expect(result.isSuccess, isTrue);
      expect(result.failure, isNull);
      expect(
        launchedUri.toString(),
        'https://pay.rev.cat/prod_token/user_123?email=user%40example.com',
      );
      expect(launchMode, LaunchMode.externalApplication);
    });

    test('returns launchFailed if launcher returns false or throws', () async {
      final r1 = await DfWebPurchaseLink.open(
        baseLink: 'https://pay.rev.cat/prod_token/',
        appUserId: 'user_123',
        launcher: (url, {mode = LaunchMode.platformDefault}) async => false,
      );
      expect(r1.failure, DfCheckoutFailure.launchFailed);
      expect(r1.isSuccess, isFalse);
      expect(r1.url, 'https://pay.rev.cat/prod_token/user_123');

      final r2 = await DfWebPurchaseLink.open(
        baseLink: 'https://pay.rev.cat/prod_token/',
        appUserId: 'user_123',
        launcher: (url, {mode = LaunchMode.platformDefault}) async {
          throw Exception('platform error');
        },
      );
      expect(r2.failure, DfCheckoutFailure.launchFailed);
      expect(r2.isSuccess, isFalse);
      expect(r2.url, 'https://pay.rev.cat/prod_token/user_123');
    });
  });
}
