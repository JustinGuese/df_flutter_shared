import 'dart:async';

import 'package:df_revenuecat/df_revenuecat.dart' hide DfPaywallPresenter;
import 'package:df_theme/df_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'contracts.dart';
import 'pro_widgets.dart';

/// Single subscription plan option displayed in [DfUpsellSheet].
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

/// Visual style and prominence of the dismiss action in [DfUpsellSheet].
enum DfUpsellDismissStyle {
  /// Asymmetric subtle text button centered at the bottom (default).
  textButton,

  /// Side-by-side equal OutlinedButton and FilledButton conforming to honest pricing.
  equalButton,
}

/// Modal or embedded upsell sheet with optional plan card and honest-pricing controls.
class DfUpsellSheet extends ConsumerWidget {
  const DfUpsellSheet({
    super.key,
    this.placement = 'feed_sheet',
    this.paywallPresenter,
    this.strings = const DfFunnelStrings(),
    this.perks,
    this.plan,
    this.headline,
    this.subtitle,
    this.footnote,
    this.ctaLabel,
    this.dismissStyle = DfUpsellDismissStyle.textButton,
    this.onDismiss,
    this.popOnCta = true,
    this.showCloseButton = false,
    this.onCta,
  });

  final String placement;
  final DfPaywallPresenter? paywallPresenter;
  final DfFunnelStrings strings;
  final List<DfPerkItem>? perks;
  final DfUpsellPlan? plan;
  final String? headline;
  final String? subtitle;
  final String? footnote;
  final String? ctaLabel;
  final DfUpsellDismissStyle dismissStyle;
  final VoidCallback? onDismiss;
  final bool popOnCta;
  final bool showCloseButton;
  final VoidCallback? onCta;

  static const String defaultCooldownKey = 'df_upsell_sheet_cooldown';
  static const Duration defaultCooldownDuration = Duration(hours: 24);

  /// Shows the upsell bottom sheet modally.
  ///
  /// Dismiss returns [DfPaywallResult.cancelled].
  /// CTA returns the result of [onCta] or [paywallPresenter], or [DfPaywallResult.cancelled]
  /// if neither was given and the launcher reports no purchase.
  static Future<DfPaywallResult> show(
    BuildContext context, {
    String placement = 'feed_sheet',
    DfPaywallPresenter? paywallPresenter,
    DfFunnelStrings strings = const DfFunnelStrings(),
    List<DfPerkItem>? perks,
    DfUpsellPlan? plan,
    String? headline,
    String? subtitle,
    String? footnote,
    String? ctaLabel,
    DfUpsellDismissStyle dismissStyle = DfUpsellDismissStyle.textButton,
    VoidCallback? onDismiss,
    bool popOnCta = true,
    bool showCloseButton = false,
    FutureOr<DfPaywallResult> Function()? onCta,
  }) async {
    final result = await showModalBottomSheet<DfPaywallResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => DfUpsellSheet(
        placement: placement,
        paywallPresenter: paywallPresenter,
        strings: strings,
        perks: perks,
        plan: plan,
        headline: headline,
        subtitle: subtitle,
        footnote: footnote,
        ctaLabel: ctaLabel,
        dismissStyle: dismissStyle,
        onDismiss: onDismiss ??
            () => Navigator.of(sheetContext).pop(DfPaywallResult.cancelled),
        popOnCta: false,
        showCloseButton: showCloseButton,
        onCta: () async {
          DfPaywallResult res = DfPaywallResult.cancelled;
          if (onCta != null) {
            res = await onCta();
          } else if (paywallPresenter != null) {
            res = await paywallPresenter(sheetContext, placement: placement);
          } else {
            await DfPaywallLauncher.show(sheetContext, placement: placement);
            res = DfPaywallResult.cancelled;
          }
          if (sheetContext.mounted && popOnCta) {
            Navigator.of(sheetContext).pop(res);
          }
        },
      ),
    );
    return result ?? DfPaywallResult.cancelled;
  }

  /// Shows the upsell bottom sheet if [cooldown] is ready.
  ///
  /// Returns `true` if shown, or `false` if blocked by cooldown.
  static Future<bool> maybeShow(
    BuildContext context, {
    DfCooldown cooldown = const DfCooldown(
      key: defaultCooldownKey,
      duration: defaultCooldownDuration,
    ),
    SharedPreferences? prefs,
    String placement = 'feed_sheet',
    DfPaywallPresenter? paywallPresenter,
    DfFunnelStrings strings = const DfFunnelStrings(),
    List<DfPerkItem>? perks,
    DfUpsellPlan? plan,
    String? headline,
    String? subtitle,
    String? footnote,
    String? ctaLabel,
    DfUpsellDismissStyle dismissStyle = DfUpsellDismissStyle.textButton,
    VoidCallback? onDismiss,
    bool popOnCta = true,
    bool showCloseButton = false,
    FutureOr<DfPaywallResult> Function()? onCta,
  }) async {
    final ready = await cooldown.isReady(prefs: prefs);
    if (!ready) return false;
    await cooldown.mark(prefs: prefs);
    if (!context.mounted) return false;
    await show(
      context,
      placement: placement,
      paywallPresenter: paywallPresenter,
      strings: strings,
      perks: perks,
      plan: plan,
      headline: headline,
      subtitle: subtitle,
      footnote: footnote,
      ctaLabel: ctaLabel,
      dismissStyle: dismissStyle,
      onDismiss: onDismiss,
      popOnCta: popOnCta,
      showCloseButton: showCloseButton,
      onCta: onCta,
    );
    return true;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trial = ref.watch(dfTrialOfferProvider).value;
    final df = context.df;
    final text = Theme.of(context).textTheme;

    final resolvedPerks =
        perks ??
        [
          DfPerkItem(
            icon: Icons.block_rounded,
            title: strings.perkZeroAdsTitle,
            body: strings.perkZeroAdsBody,
          ),
          DfPerkItem(
            icon: Icons.auto_awesome,
            title: strings.perkAiAnalystTitle,
            body: strings.perkAiAnalystBody,
          ),
          DfPerkItem(
            icon: Icons.forum_outlined,
            title: strings.perkAskAnyStoryTitle,
            body: strings.perkAskAnyStoryBody,
          ),
        ];

    void handleDismiss() {
      if (onDismiss != null) {
        onDismiss!();
      } else {
        Navigator.of(context).pop(DfPaywallResult.cancelled);
      }
    }

    void handleCta() async {
      if (popOnCta) {
        Navigator.of(context).pop();
      }
      if (onCta != null) {
        onCta!();
      } else if (paywallPresenter != null) {
        await paywallPresenter!(context, placement: placement);
      } else {
        await DfPaywallLauncher.show(context, placement: placement);
      }
    }

    final effectiveCtaLabel = ctaLabel ?? trial?.startLabel ?? strings.upsellCta;

    return Container(
      padding: EdgeInsets.all(df.spacing.lg),
      decoration: BoxDecoration(
        color: df.colors.surface,
        borderRadius: df.shape.radiusSheet,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showCloseButton)
                Row(
                  children: [
                    Text(strings.upsellEyebrow, style: df.eyebrow),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      tooltip: strings.upsellLater,
                      onPressed: handleDismiss,
                    ),
                  ],
                )
              else
                Text(strings.upsellEyebrow, style: df.eyebrow),
              SizedBox(height: df.spacing.sm),
              Text(
                headline ?? strings.upsellTitle,
                style: text.headlineSmall?.copyWith(color: df.colors.textPrimary),
              ),
              if (subtitle != null) ...[
                SizedBox(height: df.spacing.xs),
                Text(
                  subtitle!,
                  style: text.bodyMedium?.copyWith(color: df.colors.textSecondary),
                ),
              ],
              SizedBox(height: df.spacing.md),
              for (final perk in resolvedPerks)
                Padding(
                  padding: EdgeInsets.only(bottom: df.spacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(perk.icon, color: df.colors.brand.base, size: 22),
                      SizedBox(width: df.spacing.md),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              if (perk.title.isNotEmpty)
                                TextSpan(
                                  text: '${perk.title}  ',
                                  style: text.titleSmall?.copyWith(
                                    color: df.colors.textPrimary,
                                  ),
                                ),
                              TextSpan(
                                text: perk.body,
                                style: text.bodySmall?.copyWith(
                                  color: df.colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (footnote != null) ...[
                SizedBox(height: df.spacing.xs),
                Text(
                  footnote!,
                  style: text.bodySmall?.copyWith(color: df.colors.textTertiary),
                ),
              ],
              if (plan != null) ...[
                SizedBox(height: df.spacing.md),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: df.spacing.mdPlus,
                    vertical: df.spacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: df.colors.surface,
                    borderRadius: df.shape.radiusMd,
                    border: Border.all(
                      color: df.colors.brand.base.withValues(alpha: 0.6),
                      width: 1.5,
                    ),
                    boxShadow: df.cardShadow,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plan!.name,
                              style: text.titleSmall?.copyWith(
                                color: df.colors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (plan!.renewalNote != null) ...[
                              SizedBox(height: df.spacing.xxs),
                              Text(
                                plan!.renewalNote!,
                                style: text.bodySmall?.copyWith(
                                  color: df.colors.textTertiary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(width: df.spacing.md),
                      Text(
                        plan!.price,
                        style: text.titleSmall?.copyWith(
                          color: df.colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(height: df.spacing.md),
              if (dismissStyle == DfUpsellDismissStyle.equalButton)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: handleDismiss,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          side: BorderSide(color: df.colors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: df.shape.radiusButton,
                          ),
                        ),
                        child: Text(
                          strings.upsellLater,
                          style: TextStyle(
                            color: df.colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: df.spacing.md),
                    Expanded(
                      child: FilledButton(
                        onPressed: handleCta,
                        style: FilledButton.styleFrom(
                          backgroundColor: df.colors.brand.deep,
                          foregroundColor: df.colors.textOnBrand,
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: df.shape.radiusButton,
                          ),
                        ),
                        child: Text(
                          effectiveCtaLabel,
                          style: TextStyle(
                            color: df.colors.textOnBrand,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else ...[
                FilledButton(
                  onPressed: handleCta,
                  style: FilledButton.styleFrom(
                    backgroundColor: df.colors.brand.base,
                    foregroundColor: df.colors.textOnBrand,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: df.shape.radiusButton,
                    ),
                  ),
                  child: Text(effectiveCtaLabel),
                ),
                Center(
                  child: TextButton(
                    onPressed: handleDismiss,
                    child: Text(
                      strings.upsellLater,
                      style: TextStyle(color: df.colors.textTertiary),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
