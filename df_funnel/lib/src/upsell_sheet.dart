import 'dart:async';

import 'package:df_revenuecat/df_revenuecat.dart' hide DfPaywallPresenter;
import 'package:df_theme/df_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'contracts.dart';
import 'pro_widgets.dart';
import 'upsell_models.dart';
import 'upsell_parts.dart';

export 'upsell_models.dart';

/// Modal or embedded upsell sheet with optional plan card and honest-pricing controls.
///
/// Every parameter added after `perks` is optional and defaults to the original
/// look: eyebrow, title, perks, one filled CTA and a quiet "later" text button.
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

  /// When set, renders a bordered plan card with name, renewal terms and price.
  final DfUpsellPlan? plan;

  /// Overrides [DfFunnelStrings.upsellTitle].
  final String? headline;

  /// Optional line under the headline.
  final String? subtitle;

  /// Small tertiary text under the perks, above the plan card.
  final String? footnote;

  /// Overrides the trial label and [DfFunnelStrings.upsellCta].
  final String? ctaLabel;
  final DfUpsellDismissStyle dismissStyle;

  /// Defaults to popping the route with [DfPaywallResult.cancelled].
  final VoidCallback? onDismiss;

  /// Pop the enclosing route before running the CTA. Set `false` when the
  /// sheet is mounted as a page (e.g. a launch-gate paywall step).
  final bool popOnCta;

  /// Show an "x" next to the eyebrow, tooltip = [DfFunnelStrings.upsellLater].
  final bool showCloseButton;
  final VoidCallback? onCta;

  static const String defaultCooldownKey = 'df_upsell_sheet_cooldown';
  static const Duration defaultCooldownDuration = Duration(hours: 24);

  /// Shows the upsell bottom sheet modally and resolves the CTA after it closes.
  ///
  /// Dismiss returns [DfPaywallResult.cancelled]. The CTA closes the sheet,
  /// then returns the result of [onCta] when it returns a [DfPaywallResult],
  /// else of [paywallPresenter], else of [DfPaywallLauncher.show]. It never
  /// reports [DfPaywallResult.purchased] unless one of those said so.
  /// [onCta] may be any closure; a non-[DfPaywallResult] return counts as
  /// [DfPaywallResult.cancelled].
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
    bool showCloseButton = false,
    FutureOr<Object?> Function()? onCta,
  }) async {
    var ctaTapped = false;
    final closed = await showModalBottomSheet<DfPaywallResult>(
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
        onCta: () {
          ctaTapped = true;
          Navigator.of(sheetContext).pop(DfPaywallResult.cancelled);
        },
      ),
    );
    if (!ctaTapped) return closed ?? DfPaywallResult.cancelled;
    if (!context.mounted) return DfPaywallResult.cancelled;

    if (onCta != null) {
      final result = await onCta();
      return result is DfPaywallResult ? result : DfPaywallResult.cancelled;
    }
    if (paywallPresenter != null) {
      return paywallPresenter(context, placement: placement);
    }
    return DfPaywallLauncher.show(context, placement: placement);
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
    bool showCloseButton = false,
    FutureOr<Object?> Function()? onCta,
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

    Future<void> handleCta() async {
      if (popOnCta) Navigator.of(context).pop();
      if (onCta != null) {
        onCta!();
      } else if (paywallPresenter != null) {
        await paywallPresenter!(context, placement: placement);
      } else {
        await DfPaywallLauncher.show(context, placement: placement);
      }
    }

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
              for (final perk in resolvedPerks) UpsellPerkRow(perk: perk),
              if (footnote != null) ...[
                SizedBox(height: df.spacing.xs),
                Text(
                  footnote!,
                  style: text.bodySmall?.copyWith(color: df.colors.textTertiary),
                ),
              ],
              if (plan != null) ...[
                SizedBox(height: df.spacing.md),
                UpsellPlanCard(plan: plan!),
              ],
              SizedBox(height: df.spacing.md),
              UpsellActions(
                style: dismissStyle,
                ctaLabel: ctaLabel ?? trial?.startLabel ?? strings.upsellCta,
                dismissLabel: strings.upsellLater,
                onCta: handleCta,
                onDismiss: handleDismiss,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
