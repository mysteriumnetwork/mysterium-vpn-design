import 'package:flutter/material.dart';
import 'package:mysterium_vpn_design/mysterium_vpn_design.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart';

@UseCase(name: 'Dropdown', type: SettingsCard)
Widget buildSettingsCardDropdown(BuildContext context) {
  final title = context.knobs.string(label: 'Title', initialValue: 'VPN protocol');
  final subtitle = context.knobs.stringOrNull(
    label: 'Subtitle',
    initialValue: 'Refresh to get a new IP address',
  );
  final position = context.knobs.object.dropdown(
    label: 'Position',
    options: SettingsCardPosition.values,
    initialOption: SettingsCardPosition.single,
    labelBuilder: (p) => p.name,
  );
  final value = context.knobs.string(label: 'Selected value', initialValue: 'Fast (WireGuard)');

  return _scaffold(
    context,
    child: SettingsCard(
      icon: _CheckCircleIcon(),
      title: title,
      subtitle: subtitle,
      position: position,
      trailing: _DropdownTrailing(label: value),
    ),
  );
}

@UseCase(name: 'Button', type: SettingsCard)
Widget buildSettingsCardButton(BuildContext context) {
  final title = context.knobs.string(label: 'Title', initialValue: 'Reset app');
  final subtitle = context.knobs.stringOrNull(
    label: 'Subtitle',
    initialValue: "Reset when something isn't working",
  );
  final position = context.knobs.object.dropdown(
    label: 'Position',
    options: SettingsCardPosition.values,
    initialOption: SettingsCardPosition.single,
    labelBuilder: (p) => p.name,
  );
  final buttonLabel = context.knobs.string(label: 'Button label', initialValue: 'Reset');
  final badgeText = context.knobs.stringOrNull(label: 'Badge text');
  final badgeType = context.knobs.object.dropdown(
    label: 'Badge type',
    options: BadgeType.values,
    initialOption: BadgeType.neutral,
    labelBuilder: (b) => b.name,
  );

  return _scaffold(
    context,
    child: SettingsCard(
      icon: _CheckCircleIcon(),
      title: title,
      subtitle: subtitle,
      position: position,
      badgeText: badgeText,
      badgeType: badgeType,
      trailing: _TextButtonTrailing(label: buttonLabel),
    ),
  );
}

@UseCase(name: 'Bonus badge', type: SettingsCard)
Widget buildSettingsCardBonusBadge(BuildContext context) {
  final title = context.knobs.string(label: 'Title', initialValue: 'Basic 1-Year');
  final badgeText = context.knobs.string(label: 'Badge text', initialValue: '+3 bonus months');
  // A long trailing label squeezes the text column until the badge wraps below
  // the title, as the mobile account design does.
  final trailing = context.knobs.string(label: 'Trailing label', initialValue: 'Manage');
  final position = context.knobs.object.dropdown(
    label: 'Position',
    options: SettingsCardPosition.values,
    initialOption: SettingsCardPosition.single,
    labelBuilder: (p) => p.name,
  );

  return _scaffold(
    context,
    child: SettingsCard(
      title: title,
      subtitle: 'Renews on 6 Jan, 2028',
      position: position,
      badge: AppBadge(
        text: badgeText,
        type: BadgeType.brand,
        size: BadgeSize.small,
        icon: UntitledUI.gift_02,
        tooltip:
            'Your first subscription period includes 3 bonus months. '
            'After that, your plan renews every 12 months at the standard price.',
      ),
      trailing: _TextButtonTrailing(label: trailing),
    ),
  );
}

@UseCase(name: 'Toggle', type: SettingsCard)
Widget buildSettingsCardToggle(BuildContext context) {
  final title = context.knobs.string(label: 'Title', initialValue: 'Kill switch');
  final subtitle = context.knobs.stringOrNull(
    label: 'Subtitle',
    initialValue: 'Block internet when VPN drops',
  );
  final position = context.knobs.object.dropdown(
    label: 'Position',
    options: SettingsCardPosition.values,
    initialOption: SettingsCardPosition.single,
    labelBuilder: (p) => p.name,
  );
  final toggled = context.knobs.boolean(label: 'Toggled', initialValue: true);
  final badgeText = context.knobs.stringOrNull(label: 'Badge text');
  final badgeType = context.knobs.object.dropdown(
    label: 'Badge type',
    options: BadgeType.values,
    initialOption: BadgeType.neutral,
    labelBuilder: (b) => b.name,
  );

  return _scaffold(
    context,
    child: SettingsCard(
      icon: _CheckCircleIcon(),
      title: title,
      subtitle: subtitle,
      position: position,
      badgeText: badgeText,
      badgeType: badgeType,
      trailing: Switch(value: toggled, onChanged: (_) {}),
    ),
  );
}

@UseCase(name: 'Arrow', type: SettingsCard)
Widget buildSettingsCardArrow(BuildContext context) {
  final title = context.knobs.string(label: 'Title', initialValue: 'VPN protocol');
  final subtitle = context.knobs.stringOrNull(label: 'Subtitle', initialValue: 'Fast (WireGuard)');
  final position = context.knobs.object.dropdown(
    label: 'Position',
    options: SettingsCardPosition.values,
    initialOption: SettingsCardPosition.single,
    labelBuilder: (p) => p.name,
  );
  final badgeText = context.knobs.stringOrNull(label: 'Badge text');
  final badgeType = context.knobs.object.dropdown(
    label: 'Badge type',
    options: BadgeType.values,
    initialOption: BadgeType.neutral,
    labelBuilder: (b) => b.name,
  );
  final tappable = context.knobs.boolean(label: 'Tappable row', initialValue: true);

  return _scaffold(
    context,
    child: SettingsCard(
      icon: _CheckCircleIcon(),
      title: title,
      subtitle: subtitle,
      position: position,
      badgeText: badgeText,
      badgeType: badgeType,
      onTap: tappable ? () {} : null,
      trailing: const _ArrowTrailing(),
    ),
  );
}

@UseCase(name: 'Footer', type: SettingsCard)
Widget buildSettingsCardFooter(BuildContext context) {
  final title = context.knobs.string(label: 'Title', initialValue: 'Kill switch');
  final subtitle = context.knobs.stringOrNull(
    label: 'Subtitle',
    initialValue: 'Block internet when VPN drops',
  );
  final position = context.knobs.object.dropdown(
    label: 'Position',
    options: SettingsCardPosition.values,
    initialOption: SettingsCardPosition.single,
    labelBuilder: (p) => p.name,
  );
  final footerText = context.knobs.string(
    label: 'Footer text',
    initialValue: 'Requires a system VPN permission on this device.',
  );
  final toggled = context.knobs.boolean(label: 'Toggled', initialValue: true);

  return _scaffold(
    context,
    child: SettingsCard(
      icon: _CheckCircleIcon(),
      title: title,
      subtitle: subtitle,
      position: position,
      trailing: Switch(value: toggled, onChanged: (_) {}),
      footer: _FooterText(text: footerText),
    ),
  );
}

@UseCase(name: 'Group', type: SettingsCard)
Widget buildSettingsCardGroup(BuildContext context) => _scaffold(
  context,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SettingsCard(
        icon: _CheckCircleIcon(),
        title: 'Kill switch',
        subtitle: 'Block internet when VPN drops',
        position: SettingsCardPosition.top,
        trailing: Switch(value: true, onChanged: (_) {}),
      ),
      SettingsCard(
        icon: _CheckCircleIcon(),
        title: 'VPN protocol',
        subtitle: 'Fast (WireGuard)',
        position: SettingsCardPosition.middle,
        onTap: () {},
        trailing: const _ArrowTrailing(),
      ),
      SettingsCard(
        icon: _CheckCircleIcon(),
        title: 'Reset app',
        subtitle: "Reset when something isn't working",
        position: SettingsCardPosition.bottom,
        trailing: const _TextButtonTrailing(label: 'Reset'),
      ),
    ],
  ),
);

@UseCase(name: 'Promo banner', type: SettingsCard)
Widget buildSettingsCardPromoBanner(BuildContext context) {
  final text = context.knobs.string(
    label: 'Banner text',
    initialValue: r'Extend your plan by 7 days for $4.99',
  );
  // Without the row below, the banner ends the group and takes its rounding.
  final hasRowBelow = context.knobs.boolean(label: 'Row below', initialValue: true);

  return _scaffold(
    context,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SettingsCard(title: 'daniel.thomson@gmail.com', position: SettingsCardPosition.top),
        SettingsCard(
          title: 'Basic 1-Year Plan',
          subtitle: 'Renews on 25 May, 2027',
          position: hasRowBelow ? SettingsCardPosition.middle : SettingsCardPosition.bottom,
          trailing: const _TextButtonTrailing(label: 'Manage'),
          banner: PromoBar(
            variant: PromoBarVariant.inline,
            icon: const Icon(UntitledUI.calendar_plus_02),
            text: text,
            onTap: () {},
          ),
        ),
        if (hasRowBelow)
          const SettingsCard(
            title: 'Delete account',
            position: SettingsCardPosition.bottom,
            trailing: _TextButtonTrailing(label: 'Delete'),
          ),
      ],
    ),
  );
}

// ─── Scaffold ─────────────────────────────────────────────────────────────────

Widget _scaffold(BuildContext context, {required Widget child}) {
  final isMobile = context.knobs.boolean(label: 'Mobile style');
  final width = isMobile ? 343.0 : 630.0;
  final content = Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: SizedBox(width: width, child: child),
    ),
  );
  return isMobile ? ScreenTypeOverride(screenType: ScreenType.mobile, child: content) : content;
}

// ─── Trailing helpers ─────────────────────────────────────────────────────────

class _TextButtonTrailing extends StatelessWidget {
  const _TextButtonTrailing({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label,
      style: theme.textStyles.textSm.semibold.copyWith(color: theme.palette.textBrandPrimary),
    );
  }
}

class _DropdownTrailing extends StatelessWidget {
  const _DropdownTrailing({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.palette;
    return Container(
      width: 257,
      height: 40,
      decoration: BoxDecoration(
        color: palette.bgPrimary,
        border: Border.all(color: palette.borderPrimary),
        borderRadius: const BorderRadius.all(Radius.kS),
        boxShadow: [BoxShadow(color: palette.shadowXs, blurRadius: 2, offset: const Offset(0, 1))],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textStyles.textMd.regular.copyWith(color: palette.textTertiary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Icon(UntitledUI.chevron_down, size: 20, color: palette.iconPrimary),
        ],
      ),
    );
  }
}

class _ArrowTrailing extends StatelessWidget {
  const _ArrowTrailing();

  @override
  Widget build(BuildContext context) =>
      Icon(UntitledUI.chevron_right, size: 24, color: Theme.of(context).palette.iconTertiary);
}

// ─── Icon placeholder ─────────────────────────────────────────────────────────

class _CheckCircleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Icon(UntitledUI.check_circle, size: 20, color: Theme.of(context).palette.iconBrandSecondary);
}

class _FooterText extends StatelessWidget {
  const _FooterText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textStyles.textXs.regular.copyWith(color: theme.palette.textTertiary),
    );
  }
}
