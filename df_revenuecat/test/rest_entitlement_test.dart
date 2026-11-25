import 'package:df_revenuecat/df_revenuecat.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

Dio _mockDio(void Function(RequestOptions options, RequestInterceptorHandler handler) onReq) {
  final dio = Dio();
  dio.interceptors.add(InterceptorsWrapper(onRequest: onReq));
  return dio;
}

Map<String, dynamic> _subscriberData(Map<String, dynamic>? entitlement) => {
  'subscriber': {
    'entitlements': entitlement != null ? {'pro': entitlement} : <String, dynamic>{},
  },
};

void main() {
  group('dfFetchRevenueCatEntitlement', () {
    const apiKey = 'rc_pub_test_key_123';
    const entId = 'pro';

    test('active entitlement with future expires_date', () async {
      final now = DateTime.utc(2026, 6, 1, 12);
      final expires = DateTime.utc(2026, 6, 15, 12);
      final dio = _mockDio((options, handler) {
        expect(options.path, equals('https://api.revenuecat.com/v1/subscribers/user_123'));
        expect(options.headers['Authorization'], equals('Bearer $apiKey'));
        handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: _subscriberData({'expires_date': expires.toIso8601String(), 'product_identifier': 'pro_annual'}),
        ));
      });

      final snap = await dfFetchRevenueCatEntitlement(
        appUserId: 'user_123',
        publicApiKey: apiKey,
        entitlementId: entId,
        dio: dio,
        now: () => now,
      );

      expect(snap.isActive, isTrue);
      expect(snap.expiresAt, equals(expires));
      expect(snap.productId, equals('pro_annual'));
    });

    test('expired entitlement with past expires_date', () async {
      final now = DateTime.utc(2026, 6, 15, 12);
      final expires = DateTime.utc(2026, 6, 1, 12);
      final dio = _mockDio((options, handler) {
        handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: _subscriberData({'expires_date': expires.toIso8601String(), 'product_identifier': 'pro_monthly'}),
        ));
      });

      final snap = await dfFetchRevenueCatEntitlement(
        appUserId: 'user_123',
        publicApiKey: apiKey,
        entitlementId: entId,
        dio: dio,
        now: () => now,
      );

      expect(snap.isActive, isFalse);
      expect(snap.expiresAt, equals(expires));
      expect(snap.productId, equals('pro_monthly'));
    });

    test('lifetime entitlement when expires_date is null', () async {
      final dio = _mockDio((options, handler) {
        handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: _subscriberData({'expires_date': null, 'product_identifier': 'pro_lifetime'}),
        ));
      });

      final snap = await dfFetchRevenueCatEntitlement(
        appUserId: 'user_123',
        publicApiKey: apiKey,
        entitlementId: entId,
        dio: dio,
      );

      expect(snap.isActive, isTrue);
      expect(snap.expiresAt, isNull);
      expect(snap.productId, equals('pro_lifetime'));
    });

    test('404 error throws typed DfRevenueCatRestException', () async {
      final dio = _mockDio((options, handler) {
        handler.reject(DioException(
          requestOptions: options,
          response: Response(requestOptions: options, statusCode: 404),
          type: DioExceptionType.badResponse,
        ));
      });

      expect(
        () => dfFetchRevenueCatEntitlement(appUserId: 'u', publicApiKey: apiKey, entitlementId: entId, dio: dio),
        throwsA(isA<DfRevenueCatRestException>().having((e) => e.statusCode, 'statusCode', 404)),
      );
    });

    test('network error throws typed DfRevenueCatRestException', () async {
      final dio = _mockDio((options, handler) {
        handler.reject(DioException(requestOptions: options, type: DioExceptionType.connectionError));
      });

      expect(
        () => dfFetchRevenueCatEntitlement(appUserId: 'u', publicApiKey: apiKey, entitlementId: entId, dio: dio),
        throwsA(isA<DfRevenueCatRestException>()),
      );
    });

    test('URL-encodes uid including anonymous \$RCAnonymousID: ids', () async {
      const rawUid = r'$RCAnonymousID:custom-user@domain.com/test+123';
      late String interceptedPath;
      final dio = _mockDio((options, handler) {
        interceptedPath = options.path;
        handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: _subscriberData({'expires_date': null, 'product_identifier': 'pro_tier'}),
        ));
      });

      final snap = await dfFetchRevenueCatEntitlement(
        appUserId: rawUid,
        publicApiKey: apiKey,
        entitlementId: entId,
        dio: dio,
      );

      expect(snap.isActive, isTrue);
      expect(interceptedPath, equals('https://api.revenuecat.com/v1/subscribers/${Uri.encodeComponent(rawUid)}'));
    });

    test('absent entitlement returns inactive snapshot', () async {
      final dio = _mockDio((options, handler) {
        handler.resolve(Response(requestOptions: options, statusCode: 200, data: _subscriberData(null)));
      });

      final snap = await dfFetchRevenueCatEntitlement(
        appUserId: 'user_123',
        publicApiKey: apiKey,
        entitlementId: entId,
        dio: dio,
      );

      expect(snap.isActive, isFalse);
      expect(snap.expiresAt, isNull);
      expect(snap.productId, isNull);
    });
  });
}
