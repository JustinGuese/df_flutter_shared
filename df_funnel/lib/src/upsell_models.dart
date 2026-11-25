import 'package:flutter/foundation.dart';

/// Single subscription plan option displayed in `DfUpsellSheet`.
@immutable
class DfUpsellPlan {
  const DfUpsellPlan({
    required this.name,
    required this.price,
    this.renewalNote,
  });

  /// Plan tier name, e.g. "Annual".
  final String name;

  /// Price display string, e.g. "$39.99 / year".
  final String price;

  /// Optional renewal / cancellation terms below the name.
  final String? renewalNote;
}

/// Visual style and prominence of the dismiss action in `DfUpsellSheet`.
enum DfUpsellDismissStyle {
  /// Asymmetric subtle text button centered at the bottom (default).
  textButton,

  /// Side-by-side equal OutlinedButton and FilledButton conforming to honest pricing.
  equalButton,
}
