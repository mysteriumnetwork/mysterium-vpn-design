import 'package:flutter/material.dart';
import 'package:mysterium_vpn_design/mysterium_vpn_design.dart';

/// A compact key/value row for detail lists (e.g. the connection details
/// dialog).
///
/// Unlike [SettingsCard] it keeps the elevated card look on every
/// [ScreenType] and uses a denser 48px row height. Stack multiple rows and
/// set the correct [position] to form a grouped list with rounded ends and
/// inner separators.
///
/// The title takes the width it needs, up to half the row, and the value side
/// gets the rest. An overlong [value] ellipsizes. With a [trailing] action the
/// value and the action instead scale down together when they cannot fit, so
/// keep the value short on such rows.
///
/// ```dart
/// Column(
///   children: [
///     DetailCard(title: 'VPN IP', value: '195.285.15.404', position: SettingsCardPosition.top),
///     DetailCard(title: 'IP type', value: 'High-speed', position: SettingsCardPosition.bottom),
///   ],
/// )
/// ```
class DetailCard extends StatelessWidget {
  const DetailCard({
    required this.title,
    this.value,
    this.valueMuted = false,
    this.valueIcon,
    this.trailing,
    this.position = SettingsCardPosition.single,
    super.key,
  });

  /// Row label, rendered at the leading edge.
  final String title;

  /// Optional value text rendered at the trailing edge.
  final String? value;

  /// When true, [value] uses the tertiary text colour (e.g. "Hidden").
  final bool valueMuted;

  /// Optional icon rendered just before [value] (e.g. an eye-off icon).
  final Widget? valueIcon;

  /// Optional widget rendered after [value] (e.g. a refresh action). It is
  /// laid out at its natural width and scaled down if the row is too narrow.
  final Widget? trailing;

  /// Controls which corners are rounded and whether a bottom separator is
  /// drawn. Defaults to [SettingsCardPosition.single].
  final SettingsCardPosition position;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.palette;
    Widget valueSide = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: theme.spacing.s,
      children: [
        ?valueIcon,
        if (value != null)
          Flexible(
            child: Text(
              value!,
              style: theme.textStyles.textMd.regular.copyWith(
                color: valueMuted ? palette.textTertiary : palette.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ?trailing,
      ],
    );
    if (trailing != null) {
      // An action cannot ellipsize, so the whole side shrinks to fit instead.
      valueSide = FittedBox(fit: BoxFit.scaleDown, child: valueSide);
    }

    return GroupedCardShell(
      position: position,
      minHeight: 48,
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.md, vertical: theme.spacing.sm),
      // Flex would cap each side at half the row and waste what a short title leaves.
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          spacing: theme.spacing.s,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
              child: Text(
                title,
                style: theme.textStyles.textMd.regular.copyWith(color: palette.textPrimary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Expanded(
              // Without a height factor, Align fills whatever height the parent offers.
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                heightFactor: 1,
                child: valueSide,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
