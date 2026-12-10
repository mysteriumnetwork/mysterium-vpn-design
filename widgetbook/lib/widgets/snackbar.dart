import 'package:flutter/material.dart';
import 'package:mysterium_vpn_design/mysterium_vpn_design.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart';
import 'package:widgetbook_workspace/widgetbook_utils.dart';

@UseCase(name: 'Snackbar', type: Snackbar)
Widget buildSnackbar(BuildContext context) {
  final type = context.knobs.object.dropdown<SnackbarType>(
    label: 'Type',
    options: SnackbarType.values,
    initialOption: SnackbarType.brand,
    labelBuilder: (t) => t.name,
  );
  final message = context.knobs.string(
    label: 'Message',
    initialValue: 'Promo code copied to the clipboard!',
  );
  // Optional: null keeps the glyph the type selects.
  final icon = context.knobs.objectOrNull.dropdown<IconData>(
    label: 'Icon override',
    options: WidgetbookUtils.icons,
    labelBuilder: WidgetbookUtils.iconName,
  );
  // Non-null switches to Snackbar.rich, with this text semibold after the message.
  final emphasis = context.knobs.stringOrNull(label: 'Emphasised suffix (rich)');
  // Text actions (e.g. "Undo") take their colour and hover from the inverted
  // theme the Snackbar supplies, so they are worth previewing in both modes.
  final action = context.knobs.object.dropdown<_ActionKind>(
    label: 'Action',
    initialOption: _ActionKind.none,
    options: _ActionKind.values,
    labelBuilder: (it) => it.name,
  );
  final actionWidget = switch (action) {
    _ActionKind.none => null,
    _ActionKind.textButton => ButtonTertiary(
      onPressed: () {},
      size: ButtonSize.small,
      child: const Text('Undo'),
    ),
    _ActionKind.iconButton => IconButton(icon: const Icon(Icons.close, size: 16), onPressed: () {}),
  };
  return Padding(
    padding: const EdgeInsets.all(16),
    child: emphasis == null
        ? Snackbar(message: message, type: type, icon: icon, action: actionWidget)
        : Snackbar.rich(
            messageSpan: TextSpan(
              children: [
                TextSpan(text: '$message '),
                TextSpan(
                  text: emphasis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            type: type,
            icon: icon,
            action: actionWidget,
          ),
  );
}

enum _ActionKind { none, textButton, iconButton }
