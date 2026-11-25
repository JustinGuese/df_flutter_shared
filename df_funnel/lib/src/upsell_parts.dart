import 'package:df_theme/df_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'pro_widgets.dart' show DfPerkItem;
import 'upsell_models.dart';

/// Bordered plan card: name and renewal terms on the left, price on the right.
/// Internal to `DfUpsellSheet`; not exported from the package.
class UpsellPlanCard extends StatelessWidget {
  const UpsellPlanCard({super.key, required this.plan});

  final DfUpsellPlan plan;

  @override
  Widget build(BuildContext context) {
    final df = context.df;
    final text = Theme.of(context).textTheme;
    return Container(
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
                  plan.name,
                  style: text.titleSmall?.copyWith(
                    color: df.colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (plan.renewalNote != null) ...[
                  SizedBox(height: df.spacing.xxs),
                  Text(
                    plan.renewalNote!,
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
            plan.price,
            style: text.titleSmall?.copyWith(
              color: df.colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// CTA + dismiss area of `DfUpsellSheet`, in either dismiss style.
/// Internal to `DfUpsellSheet`; not exported from the package.
class UpsellActions extends StatelessWidget {
  const UpsellActions({
    super.key,
    required this.style,
    required this.ctaLabel,
    required this.dismissLabel,
    required this.onCta,
    required this.onDismiss,
  });

  final DfUpsellDismissStyle style;
  final String ctaLabel;
  final String dismissLabel;
  final VoidCallback onCta;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final df = context.df;
    final shape = RoundedRectangleBorder(borderRadius: df.shape.radiusButton);

    if (style == DfUpsellDismissStyle.equalButton) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onDismiss,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                side: BorderSide(color: df.colors.border),
                shape: shape,
              ),
              child: Text(
                dismissLabel,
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
              onPressed: onCta,
              style: FilledButton.styleFrom(
                backgroundColor: df.colors.brand.deep,
                foregroundColor: df.colors.textOnBrand,
                minimumSize: const Size.fromHeight(52),
                shape: shape,
              ),
              child: Text(
                ctaLabel,
                style: TextStyle(
                  color: df.colors.textOnBrand,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilledButton(
          onPressed: onCta,
          style: FilledButton.styleFrom(
            backgroundColor: df.colors.brand.base,
            foregroundColor: df.colors.textOnBrand,
            minimumSize: const Size.fromHeight(52),
            shape: shape,
          ),
          child: Text(ctaLabel),
        ),
        Center(
          child: TextButton(
            onPressed: onDismiss,
            child: Text(
              dismissLabel,
              style: TextStyle(color: df.colors.textTertiary),
            ),
          ),
        ),
      ],
    );
  }
}

/// One perk line: icon, optional bold title, then body. Internal to `DfUpsellSheet`.
class UpsellPerkRow extends StatelessWidget {
  const UpsellPerkRow({super.key, required this.perk});

  final DfPerkItem perk;

  @override
  Widget build(BuildContext context) {
    final df = context.df;
    final text = Theme.of(context).textTheme;
    return Padding(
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
    );
  }
}
