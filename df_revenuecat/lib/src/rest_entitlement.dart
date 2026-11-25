import 'dart:convert';
import 'package:dio/dio.dart';

/// Snapshot of an entitlement fetched from RevenueCat's REST API.
class DfEntitlementSnapshot {
  /// Whether the entitlement is currently active.
  ///
  /// Active when `expires_date` is `null` (lifetime) or after the evaluation time.
  final bool isActive;

  /// The expiration timestamp of the entitlement, or `null` for lifetime access.
  final DateTime? expiresAt;

  /// The store product identifier associated with the entitlement, if any.
  final String? productId;

  const DfEntitlementSnapshot({
    required this.isActive,
    this.expiresAt,
    this.productId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DfEntitlementSnapshot &&
          runtimeType == other.runtimeType &&
          isActive == other.isActive &&
          expiresAt == other.expiresAt &&
          productId == other.productId;

  @override
  int get hashCode => Object.hash(isActive, expiresAt, productId);

  @override
  String toString() =>
      'DfEntitlementSnapshot(isActive: $isActive, expiresAt: $expiresAt, productId: $productId)';
}

/// Typed exception thrown when RevenueCat REST API requests fail or return non-2xx status.
class DfRevenueCatRestException implements Exception {
  final String message;
  final int? statusCode;

  const DfRevenueCatRestException(this.message, {this.statusCode});

  @override
  String toString() =>
      'DfRevenueCatRestException: $message (statusCode: $statusCode)';
}

/// Fetches subscriber entitlement status from RevenueCat REST API v1.
///
/// Calls `GET https://api.revenuecat.com/v1/subscribers/{encoded uid}`.
///
/// Sends Authorization header `Bearer $publicApiKey`.
/// Active when `expires_date` is null (lifetime) or after [now] (defaults to [DateTime.now]).
/// Anonymous `$RCAnonymousID:` IDs are passed through without modification.
/// Throws [DfRevenueCatRestException] on 404, network errors, or non-2xx responses.
Future<DfEntitlementSnapshot> dfFetchRevenueCatEntitlement({
  required String appUserId,
  required String publicApiKey,
  required String entitlementId,
  Dio? dio,
  DateTime Function()? now,
}) async {
  final encodedUid = Uri.encodeComponent(appUserId);
  final url = 'https://api.revenuecat.com/v1/subscribers/$encodedUid';

  final client = dio ?? Dio();
  try {
    final response = await client.get<dynamic>(
      url,
      options: Options(
        headers: {
          'Authorization': 'Bearer $publicApiKey',
          'Accept': 'application/json',
        },
      ),
    );

    final statusCode = response.statusCode;
    if (statusCode != null && (statusCode < 200 || statusCode >= 300)) {
      throw DfRevenueCatRestException(
        'RevenueCat REST API returned HTTP $statusCode',
        statusCode: statusCode,
      );
    }

    dynamic rawData = response.data;
    if (rawData is String) {
      try {
        rawData = jsonDecode(rawData);
      } catch (e) {
        throw DfRevenueCatRestException('Failed to decode response JSON: $e');
      }
    }

    if (rawData is! Map<String, dynamic>) {
      throw DfRevenueCatRestException(
        'Invalid response body format from RevenueCat',
        statusCode: statusCode,
      );
    }

    final subscriber = rawData['subscriber'] as Map<String, dynamic>?;
    if (subscriber == null) {
      throw DfRevenueCatRestException(
        'Missing subscriber object in response',
        statusCode: statusCode,
      );
    }

    final entitlements = subscriber['entitlements'] as Map<String, dynamic>?;
    final entitlement = entitlements != null
        ? entitlements[entitlementId] as Map<String, dynamic>?
        : null;

    if (entitlement == null) {
      return const DfEntitlementSnapshot(
        isActive: false,
        expiresAt: null,
        productId: null,
      );
    }

    final expiresDateStr = entitlement['expires_date'] as String?;
    final productId =
        (entitlement['product_identifier'] ?? entitlement['product_id'])
            as String?;

    if (expiresDateStr == null) {
      return DfEntitlementSnapshot(
        isActive: true,
        expiresAt: null,
        productId: productId,
      );
    }

    final expiresAt = DateTime.tryParse(expiresDateStr)?.toUtc();
    final currentTime = (now ?? DateTime.now)().toUtc();
    final isActive = expiresAt != null && expiresAt.isAfter(currentTime);

    return DfEntitlementSnapshot(
      isActive: isActive,
      expiresAt: expiresAt,
      productId: productId,
    );
  } on DioException catch (e) {
    throw DfRevenueCatRestException(
      e.message ?? 'RevenueCat REST request failed',
      statusCode: e.response?.statusCode,
    );
  } catch (e) {
    if (e is DfRevenueCatRestException) rethrow;
    throw DfRevenueCatRestException(e.toString());
  }
}
