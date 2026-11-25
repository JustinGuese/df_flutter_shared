import 'package:df_revenuecat/df_revenuecat.dart' hide DfPaywallPresenter;
import 'package:df_theme/df_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'contracts.dart';
import 'upsell_sheet.dart';

export 'package:df_feedback_prompt/df_feedback_prompt.dart' show DfCooldown;
export 'upsell_sheet.dart' show DfUpsellPlan, DfUpsellDismissStyle, DfUpsellSheet;

/// Centralized strings used across the funnel widgets.
///
/// Prevents hard-coded copy while allowing full customization per app.
@immutable
class DfFunnelStrings {
  const DfFunnelStrings({
    this.proPillLabel = 'Try Pro free',
    this.heroEyebrow = 'PRO',
    this.heroTitle = 'Brief Tech News Pro',
    this.heroSubtitle = 'Zero ads. An AI analyst for every story.',
    this.heroCta = 'Try Pro 14 Days Free',
    this.upsellEyebrow = 'PRO',
    this.upsellTitle = 'Read more, see fewer ads.',
    this.upsellCta = 'Upgrade to Pro',
    this.upsellLater = 'Maybe later',
    this.lockedTitle = 'Unlock with Pro',
    this.lockedSubtitle = 'Tap to upgrade to premium',
    this.lockedAction = 'Upgrade',
    this.perkZeroAdsTitle = 'Zero ads',
    this.perkZeroAdsBody = 'No banners, no sponsored cards.',
    this.perkAiAnalystTitle = 'AI News Analyst',
    this.perkAiAnalystBody = 'Chat about the news with an expert.',
    this.perkAskAnyStoryTitle = 'Ask about any story',
    this.perkAskAnyStoryBody = 'One tap from the article to the answer.',
  });

  /// German strings.
  const DfFunnelStrings.de({
    this.proPillLabel = 'Pro kostenlos testen',
    this.heroEyebrow = 'PRO',
    this.heroTitle = 'Brief Tech News Pro',
    this.heroSubtitle = 'Keine Werbung. Ein KI-Analyst für jede Story.',
    this.heroCta = 'Pro 14 Tage kostenlos testen',
    this.upsellEyebrow = 'PRO',
    this.upsellTitle = 'Mehr lesen, weniger Werbung sehen.',
    this.upsellCta = 'Auf Pro upgraden',
    this.upsellLater = 'Vielleicht später',
    this.lockedTitle = 'Mit Pro freischalten',
    this.lockedSubtitle = 'Tippen, um auf Premium zu upgraden',
    this.lockedAction = 'Upgraden',
    this.perkZeroAdsTitle = 'Keine Werbung',
    this.perkZeroAdsBody = 'Keine Banner, keine gesponserten Beiträge.',
    this.perkAiAnalystTitle = 'KI-Nachrichtenanalyst',
    this.perkAiAnalystBody =
        'Mit einem Experten über die Nachrichten sprechen.',
    this.perkAskAnyStoryTitle = 'Fragen zu jedem Artikel stellen',
    this.perkAskAnyStoryBody = 'Mit einem Tippen vom Artikel zur Antwort.',
  });

  final String proPillLabel;
  final String heroEyebrow;
  final String heroTitle;
  final String heroSubtitle;
  final String heroCta;
  final String upsellEyebrow;
  final String upsellTitle;
  final String upsellCta;
  final String upsellLater;
  final String lockedTitle;
  final String lockedSubtitle;
  final String lockedAction;
  final String perkZeroAdsTitle;
  final String perkZeroAdsBody;
  final String perkAiAnalystTitle;
  final String perkAiAnalystBody;
  final String perkAskAnyStoryTitle;
  final String perkAskAnyStoryBody;
}

/// Representation of a perk listed inside [DfUpsellSheet].
@immutable
class DfPerkItem {
  const DfPerkItem({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

/// Labelled upgrade entry point for the app bar or headers (free users).
class DfProPill extends StatelessWidget {
  const DfProPill({
    super.key,
    this.onTap,
    this.placement = 'app_bar_pill',
    this.paywallPresenter,
    this.strings = const DfFunnelStrings(),
    this.icon = Icons.workspace_premium,
  });

  final VoidCallback? onTap;
  final String placement;
  final DfPaywallPresenter? paywallPresenter;
  final DfFunnelStrings strings;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final df = context.df;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: df.spacing.sm),
      child: Material(
        color: df.colors.brand.base,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap:
              onTap ??
              () {
                if (paywallPresenter != null) {
                  paywallPresenter!(context, placement: placement);
                } else {
                  DfPaywallLauncher.show(context, placement: placement);
                }
              },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: df.spacing.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: df.colors.textOnBrand),
                SizedBox(width: df.spacing.xs),
                Text(
                  strings.proPillLabel,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: df.colors.textOnBrand,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-width upgrade card; dominant action on settings or profile screens.
class DfProHeroCard extends ConsumerWidget {
  const DfProHeroCard({
    super.key,
    this.onTap,
    this.placement = 'settings_hero',
    this.paywallPresenter,
    this.strings = const DfFunnelStrings(),
    this.title,
    this.eyebrow,
    this.subtitle,
    this.ctaLabel,
  });

  final VoidCallback? onTap;
  final String placement;
  final DfPaywallPresenter? paywallPresenter;
  final DfFunnelStrings strings;
  final String? title;
  final String? eyebrow;
  final String? subtitle;
  final String? ctaLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trial = ref.watch(dfTrialOfferProvider).value;
    final df = context.df;
    final text = Theme.of(context).textTheme;
    final on = df.onGradient('brand');

    return Container(
      padding: EdgeInsets.all(df.spacing.mdPlus),
      decoration: BoxDecoration(
        gradient: df.gradient('brand'),
        borderRadius: df.shape.radiusXl,
        boxShadow: df.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow ?? strings.heroEyebrow,
            style: df.eyebrow.copyWith(color: on.withValues(alpha: 0.8)),
          ),
          SizedBox(height: df.spacing.sm),
          Text(
            title ?? strings.heroTitle,
            style: text.titleLarge?.copyWith(color: on),
          ),
          if (subtitle != null || strings.heroSubtitle.isNotEmpty) ...[
            SizedBox(height: df.spacing.xs),
            Text(
              subtitle ?? strings.heroSubtitle,
              style: text.bodyMedium?.copyWith(
                color: on.withValues(alpha: 0.9),
              ),
            ),
          ],
          SizedBox(height: df.spacing.md),
          FilledButton(
            onPressed:
                onTap ??
                () {
                  if (paywallPresenter != null) {
                    paywallPresenter!(context, placement: placement);
                  } else {
                    DfPaywallLauncher.show(context, placement: placement);
                  }
                },
            style: FilledButton.styleFrom(
              backgroundColor: on,
              foregroundColor: df.colors.brand.deep,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: df.shape.radiusButton,
              ),
            ),
            child: Text(ctaLabel ?? trial?.startLabel ?? strings.heroCta),
          ),
        ],
      ),
    );
  }
}


