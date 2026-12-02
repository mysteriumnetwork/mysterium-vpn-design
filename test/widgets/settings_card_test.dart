import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysterium_vpn_design/mysterium_vpn_design.dart';

import '../helpers/decoration.dart';
import '../helpers/hover.dart';
import '../helpers/pump_widget.dart';

/// Resting background of an interactive row — painted by the Material so the
/// ink lands above it.
Color? _rowColor(WidgetTester tester) => tester
    .widget<Material>(
      find.descendant(of: find.byType(GroupedCardShell), matching: find.byType(Material)).first,
    )
    .color;

/// Resting background of a read-only row, which carries no Material.
Color? _plainRowColor(WidgetTester tester) =>
    decorationOf(tester, find.byType(GroupedCardShell)).color;

Finder _rowInk() =>
    find.descendant(of: find.byType(GroupedCardShell), matching: find.byType(InkWell));

/// The overlay the row paints for [state].
Color? _overlay(WidgetTester tester, WidgetState state) =>
    tester.widget<InkWell>(_rowInk()).overlayColor?.resolve({state});

void main() {
  group('SettingsCard', () {
    testWidgets('renders title', (tester) async {
      await pumpWidget(tester, const SettingsCard(title: 'Account'));
      expect(find.text('Account'), findsOneWidget);
    });

    testWidgets('renders icon and subtitle', (tester) async {
      await pumpWidget(
        tester,
        const SettingsCard(
          title: 'Account',
          icon: Icon(Icons.person),
          subtitle: 'user@example.com',
        ),
      );
      expect(find.byIcon(Icons.person), findsOneWidget);
      expect(find.text('user@example.com'), findsOneWidget);
    });

    testWidgets('badge takes precedence over badgeText', (tester) async {
      await pumpWidget(
        tester,
        const SettingsCard(
          title: 'Basic 1-Year',
          badgeText: 'Cancelled',
          badge: AppBadge(text: '+3 bonus months', icon: UntitledUI.gift_02),
        ),
      );

      expect(find.text('+3 bonus months'), findsOneWidget);
      expect(find.text('Cancelled'), findsNothing);
    });

    testWidgets('renders no badge when neither is set', (tester) async {
      await pumpWidget(tester, const SettingsCard(title: 'Basic 1-Year'));
      expect(find.byType(AppBadge), findsNothing);
    });

    testWidgets('a wide badge beside a long title does not overflow', (tester) async {
      await pumpWidget(
        tester,
        const Center(
          child: SizedBox(
            width: 300,
            child: SettingsCard(
              title: 'An extraordinarily long subscription plan name',
              badge: AppBadge(text: '+12 bonus months', icon: UntitledUI.gift_02),
              trailing: Text('Manage'),
            ),
          ),
        ),
        wrapInScaffold: true,
      );

      expect(tester.takeException(), isNull);
    });

    // An overflow test cannot catch truncation: wrapping is what avoids overflow.
    testWidgets('a badge keeps its natural width when the row has room', (tester) async {
      const pill = AppBadge(text: '+3 bonus months', icon: UntitledUI.gift_02);

      await pumpWidget(tester, const Center(child: pill), wrapInScaffold: true);
      final natural = tester.getSize(find.byType(AppBadge)).width;

      await pumpWidget(
        tester,
        const Center(
          child: SizedBox(
            width: 600,
            child: SettingsCard(title: 'Pro', badge: pill, trailing: Text('Manage')),
          ),
        ),
        wrapInScaffold: true,
      );

      expect(tester.getSize(find.byType(AppBadge)).width, natural);
    });

    // A text column narrower than the badge itself must still lay out.
    testWidgets('survives a row narrower than the badge', (tester) async {
      await pumpWidget(
        tester,
        const Center(
          child: SizedBox(
            width: 120,
            child: SettingsCard(
              title: 'Basic 1-Year',
              badge: AppBadge(text: '+3 bonus months', icon: UntitledUI.gift_02),
              trailing: SizedBox(width: 72, child: Text('Manage')),
            ),
          ),
        ),
        wrapInScaffold: true,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('reports intrinsics for a row without a badge', (tester) async {
      await pumpWidget(
        tester,
        const Center(
          child: SizedBox(
            width: 400,
            child: IntrinsicHeight(child: SettingsCard(title: 'Plain row')),
          ),
        ),
        wrapInScaffold: true,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('reports intrinsics for a row with a badge', (tester) async {
      await pumpWidget(
        tester,
        const Center(
          child: SizedBox(
            width: 400,
            child: IntrinsicHeight(
              child: SettingsCard(
                title: 'Basic 1-Year',
                badge: AppBadge(text: '+3 bonus months', icon: UntitledUI.gift_02),
              ),
            ),
          ),
        ),
        wrapInScaffold: true,
      );

      expect(tester.takeException(), isNull);
    });

    // Both Figma account frames: inline on desktop, stacked on a narrow mobile
    // row whose trailing CTA leaves the text column too little width.
    testWidgets('badge sits beside the title, or under it when space runs out', (tester) async {
      Future<void> pumpAtWidth(double width) => pumpWidget(
        tester,
        Center(
          child: SizedBox(
            width: width,
            child: const SettingsCard(
              title: 'Basic 1-Year',
              badge: AppBadge(text: '+3 bonus months', icon: UntitledUI.gift_02),
              trailing: SizedBox(width: 120, child: Text('Update payment method')),
            ),
          ),
        ),
        wrapInScaffold: true,
      );

      await pumpAtWidth(700);
      var title = tester.getRect(find.text('Basic 1-Year'));
      var pill = tester.getRect(find.byType(AppBadge));
      expect(pill.left, greaterThan(title.right));

      await pumpAtWidth(300);
      title = tester.getRect(find.text('Basic 1-Year'));
      pill = tester.getRect(find.byType(AppBadge));
      expect(pill.top, greaterThanOrEqualTo(title.bottom));
      expect(pill.left, title.left);
    });

    testWidgets('a long title ellipsizes before the badge shrinks', (tester) async {
      const pill = AppBadge(text: '+3 bonus months', icon: UntitledUI.gift_02);

      await pumpWidget(tester, const Center(child: pill), wrapInScaffold: true);
      final natural = tester.getSize(find.byType(AppBadge)).width;

      await pumpWidget(
        tester,
        const Center(
          child: SizedBox(
            width: 600,
            child: SettingsCard(
              title: 'An extraordinarily long subscription plan name that will not fit',
              badge: pill,
              trailing: Text('Manage'),
            ),
          ),
        ),
        wrapInScaffold: true,
      );

      expect(tester.getSize(find.byType(AppBadge)).width, natural);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders subtitleWidget instead of subtitle string', (tester) async {
      await pumpWidget(
        tester,
        const SettingsCard(
          title: 'Link',
          subtitle: 'should be hidden',
          subtitleWidget: Text('Custom Widget'),
        ),
      );
      expect(find.text('Custom Widget'), findsOneWidget);
      expect(find.text('should be hidden'), findsNothing);
    });

    testWidgets('renders trailing widget', (tester) async {
      await pumpWidget(
        tester,
        const SettingsCard(title: 'Theme', trailing: Icon(Icons.chevron_right)),
      );
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('all positions render without error', (tester) async {
      for (final position in SettingsCardPosition.values) {
        await pumpWidget(tester, SettingsCard(title: 'Card', position: position));
        expect(find.text('Card'), findsOneWidget);
      }
    });

    testWidgets('adapts styling for desktop', (tester) async {
      await pumpWidget(
        tester,
        const SettingsCard(title: 'Desktop Card'),
        screenType: ScreenType.desktop,
      );
      expect(find.text('Desktop Card'), findsOneWidget);
    });

    testWidgets('does not render badge when badgeText is null', (tester) async {
      await pumpWidget(tester, const SettingsCard(title: 'Account'));
      expect(find.byType(AppBadge), findsNothing);
    });

    testWidgets('renders badge beside title when badgeText is set', (tester) async {
      await pumpWidget(tester, const SettingsCard(title: 'Kill switch', badgeText: 'Beta'));
      expect(find.byType(AppBadge), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);

      final badge = tester.widget<AppBadge>(find.byType(AppBadge));
      expect(badge.type, BadgeType.neutral);
      expect(badge.size, BadgeSize.small);
    });

    testWidgets('forwards badgeType to AppBadge', (tester) async {
      await pumpWidget(
        tester,
        const SettingsCard(
          title: 'Kill switch',
          badgeText: 'Warning',
          badgeType: BadgeType.warning,
        ),
      );
      final badge = tester.widget<AppBadge>(find.byType(AppBadge));
      expect(badge.type, BadgeType.warning);
      expect(find.text('Warning'), findsOneWidget);
    });

    testWidgets('renders badge in dark theme', (tester) async {
      await pumpWidget(
        tester,
        const SettingsCard(title: 'Reset app', badgeText: 'New', badgeType: BadgeType.error),
        theme: DesignSystem.darkTheme,
      );
      expect(find.byType(AppBadge), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
    });

    testWidgets('does not render footer when null', (tester) async {
      await pumpWidget(tester, const SettingsCard(title: 'Account'));
      expect(find.byKey(const Key('settings-card-footer')), findsNothing);
    });

    testWidgets('renders footer when provided', (tester) async {
      await pumpWidget(
        tester,
        const SettingsCard(
          title: 'Kill switch',
          footer: Text('Footer content', key: Key('settings-card-footer')),
        ),
      );
      expect(find.text('Kill switch'), findsOneWidget);
      expect(find.byKey(const Key('settings-card-footer')), findsOneWidget);
      expect(find.text('Footer content'), findsOneWidget);
    });

    testWidgets('renders footer together with trailing', (tester) async {
      await pumpWidget(
        tester,
        const SettingsCard(
          title: 'Theme',
          trailing: Icon(Icons.chevron_right),
          footer: Text('Footer content', key: Key('settings-card-footer')),
        ),
      );
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      expect(find.byKey(const Key('settings-card-footer')), findsOneWidget);
    });

    testWidgets('renders footer in dark theme', (tester) async {
      await pumpWidget(
        tester,
        const SettingsCard(
          title: 'Kill switch',
          footer: Text('Footer content', key: Key('settings-card-footer')),
        ),
        theme: DesignSystem.darkTheme,
      );
      expect(find.byKey(const Key('settings-card-footer')), findsOneWidget);
      expect(find.text('Footer content'), findsOneWidget);
    });
    testWidgets('calls onTap when the row is tapped', (tester) async {
      var tapped = false;
      await pumpWidget(tester, SettingsCard(title: 'Account', onTap: () => tapped = true));

      await tester.tap(find.text('Account'));

      expect(tapped, isTrue);
    });

    testWidgets('tappable row overlays bgPrimaryHover for hover, press and focus', (tester) async {
      await pumpWidget(tester, SettingsCard(title: 'Account', onTap: () {}));
      final palette = DesignSystem.lightTheme.palette;

      expect(_rowColor(tester), palette.bgPrimary);
      expect(_overlay(tester, WidgetState.hovered), palette.bgPrimaryHover);
      expect(_overlay(tester, WidgetState.pressed), palette.bgPrimaryHover);
      expect(_overlay(tester, WidgetState.focused), palette.bgPrimaryHover);
    });

    testWidgets("ink is clipped to each position's corner rounding", (tester) async {
      const expected = {
        SettingsCardPosition.single: BorderRadius.all(Radius.kS),
        SettingsCardPosition.top: BorderRadius.vertical(top: Radius.kS),
        SettingsCardPosition.middle: BorderRadius.zero,
        SettingsCardPosition.bottom: BorderRadius.vertical(bottom: Radius.kS),
      };

      for (final entry in expected.entries) {
        await pumpWidget(tester, SettingsCard(title: 'Account', position: entry.key, onTap: () {}));
        expect(
          tester.widget<InkWell>(_rowInk()).borderRadius,
          entry.value,
          reason: 'splash must not escape the ${entry.key.name} row',
        );
      }
    });

    testWidgets('a press completes without leaving the row stuck', (tester) async {
      var taps = 0;
      await pumpWidget(tester, SettingsCard(title: 'Account', onTap: () => taps++));

      final gesture = await tester.startGesture(tester.getCenter(find.text('Account')));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(taps, 1);
      expect(_rowColor(tester), DesignSystem.lightTheme.palette.bgPrimary);
    });

    testWidgets('transparent desktop row keeps the panel surface', (tester) async {
      await pumpWidget(
        tester,
        SettingsCard(title: 'Account', onTap: () {}),
        screenType: ScreenType.desktop,
      );

      expect(_rowColor(tester), Palette.transparent);
      expect(_overlay(tester, WidgetState.hovered), DesignSystem.lightTheme.palette.bgPrimaryHover);
    });

    testWidgets('tappable row uses the dark palette tokens', (tester) async {
      await pumpWidget(
        tester,
        SettingsCard(title: 'Account', onTap: () {}),
        theme: DesignSystem.darkTheme,
      );
      final palette = DesignSystem.darkTheme.palette;

      expect(_rowColor(tester), palette.bgPrimary);
      expect(_overlay(tester, WidgetState.hovered), palette.bgPrimaryHover);
    });

    testWidgets('row without onTap builds no ink and stays inert', (tester) async {
      await pumpWidget(tester, const SettingsCard(title: 'Account'));

      expect(_rowInk(), findsNothing);
      expect(
        find.descendant(of: find.byType(GroupedCardShell), matching: find.byType(Material)),
        findsNothing,
      );

      await hover(tester, find.text('Account'));

      expect(_plainRowColor(tester), DesignSystem.lightTheme.palette.bgPrimary);
    });
  });

  group('SettingsCard banner', () {
    const bannerKey = Key('banner');
    final banner = find.byKey(bannerKey);
    final shell = find.byType(GroupedCardShell);
    Finder bannerClip() => find.ancestor(of: banner, matching: find.byType(ClipRRect));

    Widget card({
      SettingsCardPosition position = SettingsCardPosition.middle,
      VoidCallback? onTap,
      VoidCallback? onBannerTap,
      Widget? footer,
    }) => Center(
      child: SizedBox(
        width: 343,
        child: SettingsCard(
          title: 'Basic 1-Year Plan',
          subtitle: 'Renews on 25 May, 2027',
          position: position,
          footer: footer,
          onTap: onTap,
          banner: PromoBar(
            key: bannerKey,
            variant: PromoBarVariant.inline,
            text: 'Extend your plan',
            onTap: onBannerTap,
          ),
        ),
      ),
    );

    testWidgets('renders no banner by default', (tester) async {
      // A Column, as in a real group: the row only shrink-wraps under unbounded height.
      await pumpWidget(tester, const Column(children: [SettingsCard(title: 'Account')]));

      expect(find.byType(PromoBar), findsNothing);
      expect(tester.getSize(shell).height, 70);
    });

    testWidgets('spans the card edge to edge, under the padded row', (tester) async {
      await pumpWidget(tester, card());

      final shellRect = tester.getRect(shell);
      final bannerRect = tester.getRect(banner);
      expect(bannerRect.left, shellRect.left);
      expect(bannerRect.right, shellRect.right);
      expect(bannerRect.bottom, shellRect.bottom);
      // The row keeps its own 70 above the 40-tall banner.
      expect(bannerRect.top - shellRect.top, 70);
      expect(shellRect.height, 110);
      expect(tester.getRect(find.text('Basic 1-Year Plan')).bottom, lessThan(bannerRect.top));
    });

    testWidgets('sits below the footer', (tester) async {
      await pumpWidget(tester, card(footer: const Text('Footer content')));

      expect(
        tester.getRect(find.text('Footer content')).bottom,
        lessThanOrEqualTo(tester.getRect(banner).top),
      );
    });

    testWidgets('the group separator is drawn beneath it', (tester) async {
      await pumpWidget(tester, card());

      final separator = find.descendant(of: shell, matching: find.byType(IgnorePointer)).last;
      expect(tester.getRect(separator).bottom, tester.getRect(banner).bottom);
      expect(tester.getSize(separator).height, 1);
    });

    testWidgets('is clipped to the rounding of the positions that end a group', (tester) async {
      const expected = {
        SettingsCardPosition.single: BorderRadius.vertical(bottom: Radius.kS),
        SettingsCardPosition.bottom: BorderRadius.vertical(bottom: Radius.kS),
      };

      for (final entry in expected.entries) {
        await pumpWidget(tester, card(position: entry.key));
        expect(
          tester.widget<ClipRRect>(bannerClip()).borderRadius,
          entry.value,
          reason: 'banner must not square off the ${entry.key.name} card',
        );
      }
    });

    testWidgets('is left unclipped where the group continues below', (tester) async {
      for (final position in [SettingsCardPosition.top, SettingsCardPosition.middle]) {
        await pumpWidget(tester, card(position: position));
        expect(bannerClip(), findsNothing, reason: position.name);
      }
    });

    testWidgets('is left unclipped on the flush desktop row', (tester) async {
      await pumpWidget(
        tester,
        card(position: SettingsCardPosition.bottom),
        screenType: ScreenType.desktop,
      );

      expect(bannerClip(), findsNothing);
      expect(tester.getRect(banner).width, tester.getRect(shell).width);
    });

    testWidgets('handles its own taps, apart from the row', (tester) async {
      var rowTaps = 0;
      var bannerTaps = 0;
      await pumpWidget(tester, card(onTap: () => rowTaps++, onBannerTap: () => bannerTaps++));

      await tester.tap(banner);
      expect((rowTaps, bannerTaps), (0, 1));

      await tester.tap(find.text('Basic 1-Year Plan'));
      expect((rowTaps, bannerTaps), (1, 1));
    });

    testWidgets('an inert banner does not hand its taps to the row', (tester) async {
      var rowTaps = 0;
      await pumpWidget(tester, card(onTap: () => rowTaps++));

      await tester.tap(banner, warnIfMissed: false);

      expect(rowTaps, 0);
    });

    testWidgets('the row ink stops where the banner starts', (tester) async {
      await pumpWidget(tester, card(onTap: () {}));

      expect(tester.getRect(_rowInk().first).bottom, tester.getRect(banner).top);
    });

    testWidgets('stretches any widget to the card width', (tester) async {
      const stripKey = Key('strip');
      await pumpWidget(
        tester,
        const Center(
          child: SizedBox(
            width: 343,
            child: SettingsCard(
              title: 'Account',
              banner: SizedBox(key: stripKey, height: 20),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byKey(stripKey)), const Size(343, 20));
    });

    testWidgets('a tappable row keeps its ink off the banner corners', (tester) async {
      await pumpWidget(tester, card(position: SettingsCardPosition.single, onTap: () {}));

      // The shell's own ink is the first one; the banner brings another.
      expect(
        tester.widget<InkWell>(_rowInk().first).borderRadius,
        const BorderRadius.vertical(top: Radius.kS),
      );
      expect(_rowColor(tester), DesignSystem.lightTheme.palette.bgPrimary);
    });

    testWidgets('a read-only row still paints the card surface behind it', (tester) async {
      await pumpWidget(tester, card(), theme: DesignSystem.darkTheme);

      expect(_plainRowColor(tester), DesignSystem.darkTheme.palette.bgPrimary);
      expect(tester.takeException(), isNull);
    });
  });
}
