import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysterium_vpn_design/mysterium_vpn_design.dart';

import '../helpers/pump_widget.dart';

void main() {
  group('Snackbar', () {
    testWidgets('renders message', (tester) async {
      await pumpWidget(tester, const Snackbar(message: 'Promo code copied'));
      expect(find.text('Promo code copied'), findsOneWidget);
    });

    testWidgets('all types render without error', (tester) async {
      for (final type in SnackbarType.values) {
        await pumpWidget(tester, Snackbar(message: type.name, type: type));
        expect(find.text(type.name), findsOneWidget);
      }
    });

    testWidgets('renders action when provided', (tester) async {
      var tapped = false;
      await pumpWidget(
        tester,
        Snackbar(
          message: 'With action',
          action: IconButton(icon: const Icon(Icons.close), onPressed: () => tapped = true),
        ),
      );
      expect(find.byIcon(Icons.close), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      expect(tapped, isTrue);
    });

    // The snackbar surface is inverted, so its action must take its brand
    // colour from the opposite theme: brand-300 on the dark surface a light
    // page shows, brand-600 on the light surface a dark page shows.
    for (final (label, isDark, expected) in const [
      ('light page', false, Color(0xFFE8AAFD)),
      ('dark page', true, Color(0xFFA924D5)),
    ]) {
      testWidgets('action resolves its colours from the inverted theme ($label)', (tester) async {
        await pumpWidget(
          tester,
          Snackbar(
            message: 'Removed',
            action: ButtonTertiary(onPressed: () {}, child: const Text('Undo')),
          ),
          theme: isDark ? DesignSystem.darkTheme : DesignSystem.lightTheme,
        );

        expect(tester.renderObject<RenderParagraph>(find.text('Undo')).text.style?.color, expected);

        // What the Snackbar hands down is the theme the action resolves from.
        final style = Theme.of(tester.element(find.byType(ButtonTertiary))).textButtonTheme.style!;
        expect(
          style.foregroundColor?.resolve({WidgetState.hovered}),
          expected,
          reason: 'hover must not darken the label into the surface',
        );
        expect(style.overlayColor?.resolve({}), isNull, reason: 'no overlay at rest');
        expect(
          style.overlayColor?.resolve({WidgetState.hovered}),
          expected.withValues(alpha: 0.16),
        );
        expect(
          style.overlayColor?.resolve({WidgetState.pressed}),
          expected.withValues(alpha: 0.24),
        );

        // Merged into the inverted theme's button style, not replacing it.
        expect(style.textStyle?.resolve({}), isNotNull);
      });

      testWidgets('a disabled action still reads as disabled ($label)', (tester) async {
        final inverse = isDark ? DesignSystem.lightTheme : DesignSystem.darkTheme;
        await pumpWidget(
          tester,
          const Snackbar(
            message: 'Removed',
            action: ButtonTertiary(onPressed: null, child: Text('Undo')),
          ),
          theme: isDark ? DesignSystem.darkTheme : DesignSystem.lightTheme,
        );

        final style = Theme.of(tester.element(find.byType(ButtonTertiary))).textButtonTheme.style!;
        const disabled = {WidgetState.disabled};

        // Holding the brand colour steady must not swallow the disabled state.
        expect(style.foregroundColor?.resolve(disabled), isNot(expected));
        expect(
          style.foregroundColor?.resolve(disabled),
          inverse.textButtonTheme.style?.foregroundColor?.resolve(disabled),
        );
        expect(
          style.iconColor?.resolve(disabled),
          inverse.textButtonTheme.style?.iconColor?.resolve(disabled),
        );
      });
    }

    testWidgets('icon overrides the type glyph and keeps its badge colours', (tester) async {
      await pumpWidget(
        tester,
        const Snackbar(
          message: 'Limit reached',
          type: SnackbarType.warning,
          icon: UntitledUI.clock_stopwatch,
        ),
      );

      expect(find.byIcon(UntitledUI.alert_triangle), findsNothing);
      const inverse = PaletteDark();
      expect(
        tester.widget<Icon>(find.byIcon(UntitledUI.clock_stopwatch)).color,
        inverse.iconWarningPrimary,
      );
      final badge = tester.widget<Container>(
        find.ancestor(
          of: find.byIcon(UntitledUI.clock_stopwatch),
          matching: find.byType(Container),
        ),
      );
      expect((badge.decoration! as BoxDecoration).color, inverse.bgWarning);
    });

    testWidgets('rich keeps span styles on top of the body style', (tester) async {
      await pumpWidget(
        tester,
        const Snackbar.rich(
          messageSpan: TextSpan(
            children: [
              TextSpan(text: 'Again in '),
              TextSpan(
                text: '12:34',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );

      final paragraph = tester.renderObject<RenderParagraph>(
        find.text('Again in 12:34', findRichText: true),
      );
      final body = DesignSystem.lightTheme.textStyles.textSm.regular;
      expect(paragraph.text.style?.color, const PaletteDark().textSecondary);
      expect(paragraph.text.style?.fontSize, body.fontSize);
      final spans = (paragraph.text as TextSpan).children!.single as TextSpan;
      expect(spans.children!.last.style?.fontWeight, FontWeight.w600);
    });

    testWidgets('omits action when null', (tester) async {
      await pumpWidget(tester, const Snackbar(message: 'No action'));
      expect(find.byType(IconButton), findsNothing);
    });
  });
}
