import 'package:df_theme/df_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Round avatar with initials.
///
/// Tint is derived deterministically from [seed] so a user or sender always
/// gets the same colour, drawn only from palette roles (no hardcoded hues).
class DfAvatar extends StatelessWidget {
  const DfAvatar({
    super.key,
    required this.name,
    required this.seed,
    this.size = 40,
  });

  /// Name or label from which initials are extracted.
  final String name;

  /// Deterministic seed (e.g. email or username) used to select a tint pair.
  final String seed;

  /// Diameter of the avatar in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.df.colors;
    final tints = <(Color, Color)>[
      (c.brand.container, c.brand.onContainer),
      (c.accent.container, c.accent.onContainer),
      (c.warning.bg, c.warning.deep),
      (c.success.bg, c.success.deep),
      (c.surfaceSunken, c.textSecondary),
    ];
    final (bg, fg) = tints[seed.hashCode.abs() % tints.length];
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bg,
        border: Border.all(color: fg.withValues(alpha: 0.12)),
      ),
      child: Text(
        dfInitialsOf(name),
        style: (textTheme.titleMedium ?? const TextStyle()).copyWith(
          color: fg,
          fontSize: size * 0.4,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          height: 1,
        ),
      ),
    );
  }
}

/// Extracts up to two uppercase initials from [name].
///
/// Splits on whitespace, dots, underscores, and hyphens.
/// Falls back to `'?'` when [name] contains no tokens.
String dfInitialsOf(String name) {
  final parts =
      name.split(RegExp(r'[\s._-]+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return (parts.first.substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
}
