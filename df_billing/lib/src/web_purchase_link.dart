import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'checkout_launcher.dart';

/// Builder and launcher for RevenueCat Web Purchase Links.
///
/// On desktop platforms (Windows / Linux) where native store in-app purchases
/// are not available, checkout directs the user to a RevenueCat-hosted purchase
/// page. The user's account ID ([appUserId]) must be appended to the link path
/// so RevenueCat can attribute the purchase and grant entitlements to that user.
abstract final class DfWebPurchaseLink {
  /// Builds the RevenueCat Web Purchase Link [Uri].
  ///
  /// Appends the percent-encoded [appUserId] to the [baseLink] path, ensuring
  /// any trailing slash on [baseLink] is cleanly handled.
  /// If [email] is provided and non-empty, it is set as the `email` query parameter.
  /// Any existing query parameters on [baseLink] are preserved.
  static Uri build({
    required String baseLink,
    required String appUserId,
    String? email,
  }) {
    if (baseLink.trim().isEmpty) {
      throw ArgumentError.value(
        baseLink,
        'baseLink',
        'Base link must not be empty',
      );
    }
    if (appUserId.trim().isEmpty) {
      throw ArgumentError.value(
        appUserId,
        'appUserId',
        'App user ID must not be empty',
      );
    }

    final uri = Uri.parse(baseLink.trim());
    var path = uri.path;
    while (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    final encodedUid = Uri.encodeComponent(appUserId.trim());
    final newPath = '$path/$encodedUid';

    final params = Map<String, String>.from(uri.queryParameters);
    if (email != null && email.trim().isNotEmpty) {
      params['email'] = email.trim();
    }

    return uri.replace(
      path: newPath,
      queryParameters: params.isEmpty ? null : params,
    );
  }

  /// Opens the RevenueCat Web Purchase Link in the external browser.
  ///
  /// Returns [DfCheckoutFailure.notConfigured] if [baseLink] is null or empty.
  /// Returns [DfCheckoutFailure.authRequired] if [appUserId] is null or empty.
  /// Never opens a link without an [appUserId].
  static Future<DfCheckoutResult> open({
    required String? baseLink,
    required String? appUserId,
    String? email,
    @visibleForTesting
    Future<bool> Function(Uri url, {LaunchMode mode})? launcher,
  }) async {
    if (baseLink == null || baseLink.trim().isEmpty) {
      return const DfCheckoutResult.failed(DfCheckoutFailure.notConfigured);
    }
    if (appUserId == null || appUserId.trim().isEmpty) {
      return const DfCheckoutResult.failed(DfCheckoutFailure.authRequired);
    }

    final target = build(
      baseLink: baseLink,
      appUserId: appUserId,
      email: email,
    );

    try {
      final launch = launcher ?? launchUrl;
      final ok = await launch(
        target,
        mode: LaunchMode.externalApplication,
      );
      return ok
          ? const DfCheckoutResult.success()
          : DfCheckoutResult.failed(
              DfCheckoutFailure.launchFailed,
              url: target.toString(),
            );
    } catch (_) {
      return DfCheckoutResult.failed(
        DfCheckoutFailure.launchFailed,
        url: target.toString(),
      );
    }
  }
}
