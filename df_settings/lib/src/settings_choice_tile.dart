import 'package:df_theme/df_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'settings_strings.dart';
import 'settings_tile.dart';

/// A single option within a [DfSettingsChoiceTile].
@immutable
class DfSettingsChoiceOption<T> {
  const DfSettingsChoiceOption({
    required this.value,
    required this.title,
    this.subtitle,
    this.leading,
    this.enabled = true,
  });

  /// Convenience factory taking string [label] and optional string [description].
  factory DfSettingsChoiceOption.text({
    required T value,
    required String label,
    String? description,
    Widget? leading,
    bool enabled = true,
  }) {
    return DfSettingsChoiceOption(
      value: value,
      title: Text(label),
      subtitle: description != null ? Text(description) : null,
      leading: leading,
      enabled: enabled,
    );
  }

  /// Value represented by this option.
  final T value;

  /// Primary label widget.
  final Widget title;

  /// Secondary description widget.
  final Widget? subtitle;

  /// Optional leading widget (e.g. icon).
  final Widget? leading;

  /// Whether this option is selectable.
  final bool enabled;
}

/// A settings tile that displays the currently selected choice and opens a
/// bottom sheet of radio options when tapped.
class DfSettingsChoiceTile<T> extends StatelessWidget {
  const DfSettingsChoiceTile({
    super.key,
    required this.title,
    required this.options,
    this.selected,
    this.value,
    this.onSelected,
    this.onChanged,
    this.subtitle,
    this.leading,
    this.trailing,
    this.sheetTitle,
    this.sheetSubtitle,
    this.strings = const DfSettingsChoiceStrings(),
    this.enabled = true,
    this.isDestructive = false,
    this.contentPadding,
    this.dense,
    this.controlAffinity = ListTileControlAffinity.trailing,
    this.selectedLabelBuilder,
  })  : assert(
          selected != null || value != null,
          'Either selected or value must be provided',
        );

  /// Convenience factory using string labels.
  factory DfSettingsChoiceTile.text({
    Key? key,
    required String title,
    required List<DfSettingsChoiceOption<T>> options,
    T? selected,
    T? value,
    ValueChanged<T>? onSelected,
    ValueChanged<T>? onChanged,
    String? subtitle,
    Widget? leading,
    Widget? trailing,
    String? sheetTitle,
    String? sheetSubtitle,
    DfSettingsStrings strings = const DfSettingsChoiceStrings(),
    bool enabled = true,
    bool isDestructive = false,
    EdgeInsetsGeometry? contentPadding,
    bool? dense,
    ListTileControlAffinity controlAffinity = ListTileControlAffinity.trailing,
    Widget Function(T)? selectedLabelBuilder,
  }) {
    return DfSettingsChoiceTile<T>(
      key: key,
      title: Text(title),
      options: options,
      selected: selected,
      value: value,
      onSelected: onSelected,
      onChanged: onChanged,
      subtitle: subtitle != null ? Text(subtitle) : null,
      leading: leading,
      trailing: trailing,
      sheetTitle: sheetTitle != null ? Text(sheetTitle) : null,
      sheetSubtitle: sheetSubtitle != null ? Text(sheetSubtitle) : null,
      strings: strings,
      enabled: enabled,
      isDestructive: isDestructive,
      contentPadding: contentPadding,
      dense: dense,
      controlAffinity: controlAffinity,
      selectedLabelBuilder: selectedLabelBuilder,
    );
  }

  /// Primary tile label.
  final Widget title;

  /// Available options presented in the bottom sheet.
  final List<DfSettingsChoiceOption<T>> options;

  /// Currently selected value.
  final T? selected;

  /// Alias for [selected].
  final T? value;

  /// Resolved current selection.
  T get selectedValue => (selected ?? value) as T;

  /// Callback when a new option is chosen.
  final ValueChanged<T>? onSelected;

  /// Alias for [onSelected].
  final ValueChanged<T>? onChanged;

  /// Resolved change callback.
  ValueChanged<T>? get effectiveOnSelected => onSelected ?? onChanged;

  /// Subtitle widget. If omitted, displays the title of the selected option.
  final Widget? subtitle;

  /// Leading widget.
  final Widget? leading;

  /// Trailing widget. Defaults to a chevron if null.
  final Widget? trailing;

  /// Title for the bottom sheet header. Defaults to [title] if omitted.
  final Widget? sheetTitle;

  /// Subtitle for the bottom sheet header.
  final Widget? sheetSubtitle;

  /// Localized strings.
  final DfSettingsStrings strings;

  /// Whether the tile is interactive.
  final bool enabled;

  /// Whether this tile is styled with destructive error colors.
  final bool isDestructive;

  /// Padding for the tile content.
  final EdgeInsetsGeometry? contentPadding;

  /// Whether the tile is dense.
  final bool? dense;

  /// Radio button position in each option row.
  final ListTileControlAffinity controlAffinity;

  /// Custom builder for formatting the selected label in the tile subtitle.
  final Widget Function(T selectedValue)? selectedLabelBuilder;

  /// Displays the choice bottom sheet directly and returns the chosen value or null.
  static Future<T?> showChoiceSheet<T>({
    required BuildContext context,
    required T selected,
    required List<DfSettingsChoiceOption<T>> options,
    Widget? title,
    Widget? subtitle,
    DfSettingsStrings strings = const DfSettingsChoiceStrings(),
    bool? dense,
    ListTileControlAffinity controlAffinity = ListTileControlAffinity.trailing,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final df = sheetContext.df;
        final sheetHeaderTitle = title;

        return SafeArea(
          child: Material(
            color: df.colors.surface,
            borderRadius: df.shape.radiusSheet,
            clipBehavior: Clip.antiAlias,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetContext).size.height * 0.85,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        margin: EdgeInsets.symmetric(vertical: df.spacing.sm),
                        decoration: BoxDecoration(
                          color: df.colors.hairline,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  if (sheetHeaderTitle != null || subtitle != null) ...[
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: df.spacing.lg,
                        vertical: df.spacing.xs,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (sheetHeaderTitle != null)
                            DefaultTextStyle.merge(
                              style: Theme.of(sheetContext)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: df.colors.textPrimary,
                                  ),
                              child: sheetHeaderTitle,
                            ),
                          if (subtitle != null) ...[
                            SizedBox(height: df.spacing.xxs),
                            DefaultTextStyle.merge(
                              style: Theme.of(sheetContext)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: df.colors.textSecondary,
                                  ),
                              child: subtitle,
                            ),
                          ],
                        ],
                      ),
                    ),
                    Divider(
                      height: df.spacing.md,
                      thickness: 1,
                      color: df.colors.hairline,
                    ),
                  ],
                  RadioGroup<T>(
                    groupValue: selected,
                    onChanged: (val) {
                      if (val != null) {
                        Navigator.of(sheetContext).pop(val);
                      }
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final option in options) ...[
                          Builder(
                            builder: (context) {
                              final isSelected = option.value == selected;
                              final radio = IgnorePointer(
                                ignoring: !option.enabled,
                                child: Radio<T>(
                                  value: option.value,
                                  activeColor: df.colors.brand.deep,
                                ),
                              );
                              final isLeading = controlAffinity ==
                                  ListTileControlAffinity.leading;

                              return ListTile(
                                leading:
                                    isLeading ? radio : option.leading,
                                trailing:
                                    isLeading ? option.leading : radio,
                                title: DefaultTextStyle.merge(
                                  style: TextStyle(
                                    color: option.enabled
                                        ? df.colors.textPrimary
                                        : df.colors.textDisabled,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                  child: option.title,
                                ),
                                subtitle: option.subtitle != null
                                    ? DefaultTextStyle.merge(
                                        style: TextStyle(
                                          color: option.enabled
                                              ? df.colors.textSecondary
                                              : df.colors.textDisabled,
                                        ),
                                        child: option.subtitle!,
                                      )
                                    : null,
                                dense: dense,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: df.spacing.lg,
                                  vertical: df.spacing.xxs,
                                ),
                                onTap: option.enabled
                                    ? () => Navigator.of(sheetContext)
                                        .pop(option.value)
                                    : null,
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: df.spacing.sm),
                ],
              ),
            ),
          ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedOption =
        options.where((o) => o.value == selectedValue).firstOrNull;

    Widget? effectiveSubtitle = subtitle;
    if (effectiveSubtitle == null) {
      if (selectedLabelBuilder != null) {
        effectiveSubtitle = selectedLabelBuilder!(selectedValue);
      } else if (selectedOption != null) {
        effectiveSubtitle = selectedOption.title;
      }
    }

    return DfSettingsTile(
      title: title,
      subtitle: effectiveSubtitle,
      leading: leading,
      trailing: trailing,
      enabled: enabled,
      isDestructive: isDestructive,
      contentPadding: contentPadding,
      dense: dense,
      onTap: enabled && effectiveOnSelected != null
          ? () async {
              final result = await showChoiceSheet<T>(
                context: context,
                selected: selectedValue,
                options: options,
                title: sheetTitle ?? title,
                subtitle: sheetSubtitle,
                strings: strings,
                dense: dense,
                controlAffinity: controlAffinity,
              );
              if (result != null && result != selectedValue) {
                effectiveOnSelected?.call(result);
              }
            }
          : null,
    );
  }
}
