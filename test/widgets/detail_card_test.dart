import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysterium_vpn_design/mysterium_vpn_design.dart';

import '../helpers/pump_widget.dart';

void main() {
  group('DetailCard', () {
    testWidgets('renders title and value', (tester) async {
      await pumpWidget(tester, const DetailCard(title: 'VPN IP', value: '203.0.113.5'));
      expect(find.text('VPN IP'), findsOneWidget);
      expect(find.text('203.0.113.5'), findsOneWidget);
    });

    testWidgets('muted value uses the tertiary text colour', (tester) async {
      await pumpWidget(tester, const DetailCard(title: 'My IP', value: 'Hidden', valueMuted: true));
      final value = tester.widget<Text>(find.text('Hidden'));
      final palette = DesignSystem.lightTheme.palette;
      expect(value.style?.color, palette.textTertiary);
    });

    testWidgets('renders valueIcon and trailing widgets', (tester) async {
      await pumpWidget(
        tester,
        const DetailCard(
          title: 'My IP',
          value: 'Hidden',
          valueIcon: Icon(UntitledUI.eye_off, size: 24),
          trailing: Icon(UntitledUI.refresh_cw_02, size: 20),
        ),
      );
      expect(find.byIcon(UntitledUI.eye_off), findsOneWidget);
      expect(find.byIcon(UntitledUI.refresh_cw_02), findsOneWidget);
    });

    testWidgets('overlong value ellipsizes instead of overflowing', (tester) async {
      const longValue = '2001:0db8:85a3:0000:0000:8a2e:0370:7334:abcd:ef01:2345:6789';
      await pumpWidget(
        tester,
        const SizedBox(
          width: 300,
          child: DetailCard(title: 'VPN IP', value: longValue),
        ),
      );
      expect(tester.takeException(), isNull);
      final value = tester.widget<Text>(find.text(longValue));
      expect(value.overflow, TextOverflow.ellipsis);
    });

    Widget atWidth(double width, Widget card) => Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, child: card),
    );

    // Each side used to stop at half the row, however short the other was.
    testWidgets('a short title leaves its room to the value', (tester) async {
      const value = '2001:db8:85a3::8a2e:370';
      const card = DetailCard(title: 'IP', value: value);

      await pumpWidget(tester, atWidth(800, card));
      final natural = tester.getSize(find.text(value)).width;

      await pumpWidget(tester, atWidth(natural + 120, card));
      expect(tester.getSize(find.text(value)).width, natural);
    });

    testWidgets('an overlong title stops at half the row', (tester) async {
      const title = 'A title far too long for this row to show';
      await pumpWidget(tester, atWidth(300, const DetailCard(title: title, value: 'On')));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.text(title)).width, lessThanOrEqualTo(150));
    });

    // An action cannot ellipsize, so the value and the action shrink together.
    testWidgets('a row with an action scales down instead of overflowing', (tester) async {
      const action = Key('action');
      const card = DetailCard(
        title: 'IP pool',
        value: '128',
        trailing: SizedBox(key: action, width: 200, height: 20),
      );

      await pumpWidget(tester, atWidth(800, card));
      expect(tester.getRect(find.byKey(action)).width, 200);

      await pumpWidget(tester, atWidth(260, card));
      expect(tester.takeException(), isNull);
      final shrunk = tester.getRect(find.byKey(action));
      expect(shrunk.width, lessThan(200));
      expect(shrunk.right, lessThanOrEqualTo(tester.getRect(find.byType(DetailCard)).right));
    });

    testWidgets('stays compact when its parent offers more height', (tester) async {
      for (final trailing in <Widget?>[null, const SizedBox(width: 40, height: 20)]) {
        await pumpWidget(
          tester,
          Center(
            child: DetailCard(title: 'VPN IP', value: '203.0.113.5', trailing: trailing),
          ),
        );
        expect(tester.getSize(find.byType(DetailCard)).height, 48, reason: 'trailing: $trailing');
      }
    });

    testWidgets('top and middle positions draw a bottom separator', (tester) async {
      for (final position in SettingsCardPosition.values) {
        await pumpWidget(tester, DetailCard(title: 'Row', value: 'Value', position: position));
        final expectsBorder =
            position == SettingsCardPosition.top || position == SettingsCardPosition.middle;
        expect(
          find.byType(Positioned),
          expectsBorder ? findsOneWidget : findsNothing,
          reason: 'position: $position',
        );
      }
    });

    testWidgets('renders in dark theme', (tester) async {
      await pumpWidget(
        tester,
        const DetailCard(title: 'Protocol', value: 'WireGuard'),
        theme: DesignSystem.darkTheme,
      );
      expect(find.text('Protocol'), findsOneWidget);
      expect(find.text('WireGuard'), findsOneWidget);
    });
  });
}
