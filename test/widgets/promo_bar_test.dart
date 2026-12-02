import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysterium_vpn_design/mysterium_vpn_design.dart';

import '../helpers/hover.dart';
import '../helpers/pump_widget.dart';

Color? _fill(WidgetTester tester) =>
    tester.widget<RawMaterialButton>(find.byType(RawMaterialButton)).fillColor;

Text _message(WidgetTester tester, String text) => tester.widget<Text>(find.text(text));

/// Shadow depth of the bar's surface; it grows when a Material button lifts.
double _elevation(WidgetTester tester) => tester
    .widget<Material>(
      find.descendant(of: find.byType(RawMaterialButton), matching: find.byType(Material)).first,
    )
    .elevation;

/// The icon theme an icon inside the bar resolves to.
IconThemeData _iconTheme(WidgetTester tester, IconData icon) =>
    IconTheme.of(tester.element(find.byIcon(icon)));

void main() {
  group('PromoBar', () {
    testWidgets('renders text', (tester) async {
      await pumpWidget(tester, const PromoBar(text: 'Upgrade today'));
      expect(find.text('Upgrade today'), findsOneWidget);
    });

    testWidgets('renders leading icon when provided', (tester) async {
      await pumpWidget(tester, const PromoBar(text: 'Promo', icon: Icon(Icons.star)));
      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('fires onTap when tapped', (tester) async {
      var tapped = false;
      await pumpWidget(tester, PromoBar(text: 'Tap me', onTap: () => tapped = true));
      await tester.tap(find.text('Tap me'));
      expect(tapped, isTrue);
    });

    testWidgets('hides trailing chevron when onTap is null', (tester) async {
      await pumpWidget(tester, const PromoBar(text: 'Read only'));
      expect(find.byType(IconButton), findsNothing);
    });

    testWidgets('defaults to the standalone variant', (tester) async {
      await pumpWidget(tester, PromoBar(text: 'Promo', icon: const Icon(Icons.star), onTap: () {}));

      expect(_fill(tester), Palette.brand.shade300);
      final message = _message(tester, 'Promo');
      expect(message.textAlign, TextAlign.center);
      expect(message.style?.fontSize, DesignSystem.lightTheme.textStyles.textSm.semibold.fontSize);
      expect(message.style?.color, Palette.grayLight.shade800);
      expect(_iconTheme(tester, Icons.star).color, Palette.brand.shade700);
      expect(_iconTheme(tester, Icons.chevron_right).color, Palette.grayLight.shade800);
      expect(_iconTheme(tester, Icons.chevron_right).size, 24);
    });

    testWidgets('the standalone variant looks the same in dark theme', (tester) async {
      await pumpWidget(tester, const PromoBar(text: 'Promo'), theme: DesignSystem.darkTheme);

      expect(_fill(tester), Palette.brand.shade300);
      expect(_message(tester, 'Promo').style?.color, Palette.grayLight.shade800);
    });

    // Pins the look existing callers already ship with.
    testWidgets('the standalone variant keeps its height and per-screen padding', (tester) async {
      final spacing = DesignSystem.lightTheme.spacing;

      for (final (screenType, horizontal) in [
        (ScreenType.mobile, spacing.md),
        (ScreenType.desktop, spacing.xl5),
      ]) {
        await pumpWidget(
          tester,
          Center(
            child: SizedBox(
              width: 800,
              child: PromoBar(text: 'Promo', icon: const Icon(Icons.star), onTap: () {}),
            ),
          ),
          screenType: screenType,
        );

        final rect = tester.getRect(find.byType(PromoBar));
        expect(rect.height, 32, reason: screenType.name);
        expect(
          tester.getRect(find.byIcon(Icons.star)).left - rect.left,
          horizontal,
          reason: screenType.name,
        );
        expect(
          rect.right - tester.getRect(find.byIcon(Icons.chevron_right)).right,
          horizontal,
          reason: screenType.name,
        );
      }
    });

    testWidgets('the standalone variant still lifts on hover', (tester) async {
      await pumpWidget(tester, PromoBar(text: 'Promo', onTap: () {}));
      expect(_elevation(tester), 0);

      await hover(tester, find.text('Promo'));
      await tester.pumpAndSettle();

      expect(_elevation(tester), 4);
    });

    testWidgets('a custom action icon replaces the chevron', (tester) async {
      await pumpWidget(tester, PromoBar(text: 'Promo', actionIcon: Icons.close, onTap: () {}));

      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsNothing);
    });
  });

  group('PromoBar inline variant', () {
    const offer = r'Extend your plan by 7 days for $4.99';

    Widget bar({VoidCallback? onTap, String text = offer}) => PromoBar(
      variant: PromoBarVariant.inline,
      icon: const Icon(UntitledUI.calendar_plus_02),
      text: text,
      onTap: onTap,
    );

    for (final (name, theme) in [
      ('light', DesignSystem.lightTheme),
      ('dark', DesignSystem.darkTheme),
    ]) {
      testWidgets('reads its colours from the $name palette', (tester) async {
        await pumpWidget(tester, bar(onTap: () {}), theme: theme);
        final palette = theme.palette;

        expect(_fill(tester), palette.bgSecondarySelected);
        expect(_message(tester, offer).style?.color, palette.textPrimary);
        expect(_iconTheme(tester, UntitledUI.calendar_plus_02).color, palette.textPrimarySelected);
        expect(_iconTheme(tester, UntitledUI.chevron_right).color, palette.iconSecondary);
      });
    }

    testWidgets('uses a start-aligned textXs semibold message', (tester) async {
      await pumpWidget(tester, bar());
      final expected = DesignSystem.lightTheme.textStyles.textXs.semibold;

      final message = _message(tester, offer);
      expect(message.textAlign, TextAlign.start);
      expect(message.style?.fontSize, expected.fontSize);
      expect(message.style?.fontWeight, expected.fontWeight);
    });

    testWidgets('draws 20px icons in 24px boxes', (tester) async {
      await pumpWidget(tester, bar(onTap: () {}));

      expect(_iconTheme(tester, UntitledUI.calendar_plus_02).size, 20);
      expect(_iconTheme(tester, UntitledUI.chevron_right).size, 20);
      expect(tester.getSize(find.byIcon(UntitledUI.calendar_plus_02)), const Size.square(24));
      expect(tester.getSize(find.byIcon(UntitledUI.chevron_right)), const Size.square(24));
      expect(tester.getSize(find.byType(IconButton)), const Size.square(24));
    });

    testWidgets('is 40 tall with a one-line message and keeps mobile padding on desktop', (
      tester,
    ) async {
      await pumpWidget(
        tester,
        Center(
          child: SizedBox(width: 630, child: bar(onTap: () {})),
        ),
        screenType: ScreenType.desktop,
      );
      final spacing = DesignSystem.lightTheme.spacing;

      final rect = tester.getRect(find.byType(PromoBar));
      expect(rect.height, 40);
      expect(tester.getRect(find.byIcon(UntitledUI.calendar_plus_02)).left - rect.left, spacing.md);
      expect(rect.right - tester.getRect(find.byIcon(UntitledUI.chevron_right)).right, spacing.md);
    });

    testWidgets('keeps the icon one small gap from the message', (tester) async {
      await pumpWidget(tester, bar(onTap: () {}));

      expect(
        tester.getRect(find.text(offer)).left -
            tester.getRect(find.byIcon(UntitledUI.calendar_plus_02)).right,
        DesignSystem.lightTheme.spacing.s,
      );
    });

    // Inside a card a lifted button would cast its shadow over the row above.
    testWidgets('stays flat on hover and while pressed', (tester) async {
      await pumpWidget(tester, bar(onTap: () {}));

      await hover(tester, find.text(offer));
      await tester.pumpAndSettle();
      expect(_elevation(tester), 0);

      final press = await tester.startGesture(tester.getCenter(find.text(offer)));
      await tester.pumpAndSettle();
      expect(_elevation(tester), 0);
      await press.up();
      await tester.pumpAndSettle();
    });

    testWidgets('points the chevron the other way in right-to-left text', (tester) async {
      await pumpWidget(
        tester,
        Directionality(
          textDirection: TextDirection.rtl,
          child: bar(onTap: () {}),
        ),
      );

      expect(find.byIcon(UntitledUI.chevron_left), findsOneWidget);
      expect(find.byIcon(UntitledUI.chevron_right), findsNothing);
      // It also moves to the left end, ahead of which the message starts.
      expect(
        tester.getRect(find.byIcon(UntitledUI.chevron_left)).left,
        lessThan(tester.getRect(find.text(offer)).left),
      );
    });

    testWidgets('a long message wraps instead of overflowing', (tester) async {
      const long =
          r'Verlängere dein Abo um 7 Tage für 4,99 $ und bleib ohne Unterbrechung geschützt';
      await pumpWidget(
        tester,
        Center(
          child: SizedBox(
            width: 288,
            child: bar(onTap: () {}, text: long),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      // Three lines at most, inside the small vertical padding.
      final style = _message(tester, long).style!;
      final line = style.fontSize! * style.height!;
      expect(
        tester.getSize(find.byType(PromoBar)).height,
        3 * line + 2 * DesignSystem.lightTheme.spacing.s,
      );
    });

    testWidgets('fires onTap from the message and from the chevron', (tester) async {
      var taps = 0;
      await pumpWidget(tester, bar(onTap: () => taps++));

      await tester.tap(find.text(offer));
      await tester.tap(find.byIcon(UntitledUI.chevron_right));

      expect(taps, 2);
    });

    testWidgets('hides the chevron when it is not tappable', (tester) async {
      await pumpWidget(tester, bar());

      expect(find.byIcon(UntitledUI.chevron_right), findsNothing);
    });

    testWidgets('stays 40 tall with no icons at all', (tester) async {
      await pumpWidget(
        tester,
        const Center(
          child: PromoBar(variant: PromoBarVariant.inline, text: offer),
        ),
      );

      expect(tester.getSize(find.byType(PromoBar)).height, 40);
    });
  });

  group('PromoBar loading', () {
    for (final variant in PromoBarVariant.values) {
      testWidgets('the ${variant.name} bar swaps its chevron for a spinner and ignores taps', (
        tester,
      ) async {
        var taps = 0;
        await pumpWidget(
          tester,
          PromoBar(variant: variant, text: 'Promo', loading: true, onTap: () => taps++),
        );

        expect(find.byType(LoadingIndicator), findsOneWidget);
        expect(find.byType(IconButton), findsNothing);
        expect(tester.widget<RawMaterialButton>(find.byType(RawMaterialButton)).onPressed, isNull);

        await tester.tap(find.text('Promo'), warnIfMissed: false);
        await tester.tap(find.byType(LoadingIndicator), warnIfMissed: false);
        expect(taps, 0);
      });
    }

    testWidgets('is off by default', (tester) async {
      await pumpWidget(tester, PromoBar(text: 'Promo', onTap: () {}));

      expect(find.byType(LoadingIndicator), findsNothing);
      expect(find.byType(IconButton), findsOneWidget);
    });

    testWidgets('shows the spinner on a bar with no tap handler too', (tester) async {
      await pumpWidget(tester, const PromoBar(text: 'Promo', loading: true));

      expect(find.byType(LoadingIndicator), findsOneWidget);
    });

    // A bar that resized or recoloured would make the card around it jump.
    testWidgets('the spinner takes the chevron slot and colour, and the bar keeps its size', (
      tester,
    ) async {
      Widget bar({required bool loading}) => Center(
        child: SizedBox(
          width: 343,
          child: PromoBar(
            variant: PromoBarVariant.inline,
            icon: const Icon(UntitledUI.calendar_plus_02),
            text: 'Promo',
            loading: loading,
            onTap: () {},
          ),
        ),
      );

      await pumpWidget(tester, bar(loading: false));
      final idle = tester.getRect(find.byType(PromoBar));
      final chevronSlot = tester.getRect(find.byType(IconButton));
      final fill = _fill(tester);

      await pumpWidget(tester, bar(loading: true));
      final spinner = find.byType(LoadingIndicator);
      final spinnerSlot = find.ancestor(of: spinner, matching: find.byType(SizedBox)).first;

      expect(tester.getRect(spinnerSlot), chevronSlot);
      expect(tester.getRect(find.byType(PromoBar)), idle);
      expect(_fill(tester), fill);
      expect(tester.widget<LoadingIndicator>(spinner).size, 16);
      expect(
        tester.widget<LoadingIndicator>(spinner).color,
        DesignSystem.lightTheme.palette.iconSecondary,
      );
    });
  });
}
