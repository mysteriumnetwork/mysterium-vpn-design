import 'package:flutter/material.dart';
import 'package:mysterium_vpn_design/mysterium_vpn_design.dart';

/// Visual style of a [PromoBar].
enum PromoBarVariant {
  /// Page-level banner that stands on its own: brand fill, centred `textSm`
  /// message, and roomier horizontal padding on desktop. Looks the same in
  /// light and dark.
  standalone,

  /// Compact strip that sits inside a card or grouped list, for example as a
  /// [SettingsCard.banner]: selected-surface fill, start-aligned `textXs`
  /// message, 20px icons. Follows the theme and the text direction, and stays
  /// flat on hover and press so no shadow spills onto the card.
  inline,
}

/// A full-width promotional banner with an optional leading [icon], a
/// [text] message, and a trailing chevron when [onTap] is set.
///
/// [variant] picks the look: [PromoBarVariant.standalone] for a page-level
/// announcement, [PromoBarVariant.inline] for an offer attached to a card.
/// When [onTap] is null the trailing chevron is hidden and the banner is
/// non-interactive. While [loading], a spinner takes the chevron's place and
/// taps are ignored.
///
/// ```dart
/// SettingsCard(
///   title: 'Basic 1-Year Plan',
///   subtitle: 'Renews on 25 May, 2027',
///   position: SettingsCardPosition.middle,
///   banner: PromoBar(
///     variant: PromoBarVariant.inline,
///     icon: const Icon(UntitledUI.calendar_plus_02),
///     text: r'Extend your plan by 7 days for $4.99',
///     onTap: onExtend,
///   ),
/// )
/// ```
class PromoBar extends StatelessWidget {
  const PromoBar({
    required this.text,
    this.onTap,
    this.icon,
    this.actionIcon,
    this.variant = PromoBarVariant.standalone,
    this.loading = false,
    super.key,
  });

  /// Optional leading widget, laid out in a 24×24 box. An [Icon] takes its
  /// colour (and, for [PromoBarVariant.inline], its 20px size) from the
  /// ambient [IconTheme]; any other widget must style itself.
  final Widget? icon;

  /// Trailing icon shown only when [onTap] is set. Defaults to the chevron
  /// that matches [variant].
  final IconData? actionIcon;

  /// Promo message (wraps up to 3 lines, then ellipsizes).
  final String text;

  /// Tap handler. When null the banner is non-interactive and the
  /// trailing icon is hidden.
  final VoidCallback? onTap;

  /// Visual style. Defaults to [PromoBarVariant.standalone].
  final PromoBarVariant variant;

  /// Shows a spinner in the trailing slot and ignores taps, for the wait
  /// that follows [onTap]. The bar keeps its size and colours.
  final bool loading;

  _PromoBarStyle _style(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.palette;
    final spacing = theme.spacing;
    return switch (variant) {
      PromoBarVariant.standalone => _PromoBarStyle(
        fill: Palette.brand.shade300,
        flat: false,
        density: VisualDensity.compact,
        padding: EdgeInsets.symmetric(
          horizontal: ScreenType.of(context) == ScreenType.desktop ? spacing.xl5 : spacing.md,
          vertical: spacing.xs,
        ),
        iconTheme: IconThemeData(color: Palette.brand.shade700),
        textStyle: theme.textStyles.textSm.semibold.copyWith(color: Palette.grayLight.shade800),
        textAlign: TextAlign.center,
        actionIcon: Icons.chevron_right,
        actionTheme: IconThemeData(color: Palette.grayLight.shade800),
      ),
      PromoBarVariant.inline => _PromoBarStyle(
        fill: palette.bgSecondarySelected,
        flat: true,
        // Standard, so the 40 minimum height holds for a message with no icons.
        density: VisualDensity.standard,
        padding: EdgeInsets.symmetric(horizontal: spacing.md, vertical: spacing.s),
        iconTheme: IconThemeData(color: palette.textPrimarySelected, size: 20),
        textStyle: theme.textStyles.textXs.semibold.copyWith(color: palette.textPrimary),
        textAlign: TextAlign.start,
        // The font glyph does not mirror itself the way Material's chevron does.
        actionIcon: Directionality.of(context) == TextDirection.rtl
            ? UntitledUI.chevron_left
            : UntitledUI.chevron_right,
        actionTheme: IconThemeData(color: palette.iconSecondary, size: 20),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = _style(context);
    return RawMaterialButton(
      onPressed: loading ? null : onTap,
      visualDensity: style.density,
      elevation: 0,
      // 4/4/8 are the Material defaults the standalone bar has always had.
      hoverElevation: style.flat ? 0 : 4,
      focusElevation: style.flat ? 0 : 4,
      highlightElevation: style.flat ? 0 : 8,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      fillColor: style.fill,
      constraints: const BoxConstraints(minHeight: 40, minWidth: double.infinity),
      child: Padding(
        padding: style.padding,
        child: Row(
          spacing: theme.spacing.s,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null)
              IconTheme(
                data: style.iconTheme,
                child: SizedBox.square(dimension: 24, child: icon),
              ),
            Expanded(
              child: Text(
                text,
                style: style.textStyle,
                textAlign: style.textAlign,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (loading)
              SizedBox.square(
                dimension: 24,
                child: Center(child: LoadingIndicator(color: style.actionTheme.color, size: 16)),
              )
            else if (onTap != null)
              IconButton(
                style: IconButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  minimumSize: Size.zero,
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: onTap,
                icon: IconTheme.merge(
                  data: style.actionTheme,
                  child: SizedBox.square(
                    dimension: 24,
                    child: Icon(actionIcon ?? style.actionIcon),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Per-variant tokens resolved once per build.
class _PromoBarStyle {
  const _PromoBarStyle({
    required this.fill,
    required this.flat,
    required this.density,
    required this.padding,
    required this.iconTheme,
    required this.textStyle,
    required this.textAlign,
    required this.actionIcon,
    required this.actionTheme,
  });

  final Color fill;

  /// Whether hover, focus and press leave the bar without a shadow.
  final bool flat;
  final VisualDensity density;
  final EdgeInsets padding;
  final IconThemeData iconTheme;
  final TextStyle textStyle;
  final TextAlign textAlign;
  final IconData actionIcon;
  final IconThemeData actionTheme;
}
