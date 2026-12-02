import 'package:flutter/material.dart';
import 'package:mysterium_vpn_design/mysterium_vpn_design.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart';

@UseCase(name: 'PromoBar', type: PromoBar)
Widget buildPromoBar(BuildContext context) {
  final variant = context.knobs.object.dropdown(
    label: 'Variant',
    options: PromoBarVariant.values,
    initialOption: PromoBarVariant.standalone,
    labelBuilder: (v) => v.name,
  );
  final text = context.knobs.string(
    label: 'Text',
    initialValue: 'Upgrade to Plus and unlock all features',
  );
  final hasIcon = context.knobs.boolean(label: 'Show leading icon', initialValue: true);
  final tappable = context.knobs.boolean(label: 'Tappable', initialValue: true);
  final loading = context.knobs.boolean(label: 'Loading');
  final isInline = variant == PromoBarVariant.inline;
  final bar = PromoBar(
    variant: variant,
    text: text,
    loading: loading,
    onTap: tappable ? () {} : null,
    icon: hasIcon ? Icon(isInline ? UntitledUI.calendar_plus_02 : UntitledUI.stars_01) : null,
  );
  // The inline variant lives inside a card, so preview it at card width.
  return isInline ? Center(child: SizedBox(width: 343, child: bar)) : bar;
}
