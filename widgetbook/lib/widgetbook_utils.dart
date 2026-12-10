import 'package:flutter/widgets.dart';
import 'package:mysterium_vpn_design/mysterium_vpn_design.dart';

abstract class WidgetbookUtils {
  const WidgetbookUtils._();

  static const Map<String, IconData> namedIcons = {
    'activity': UntitledUI.activity,
    'alert_circle': UntitledUI.alert_circle,
    'arrow_down': UntitledUI.arrow_down,
    'arrow_left': UntitledUI.arrow_left,
    'arrow_right': UntitledUI.arrow_right,
    'arrow_up': UntitledUI.arrow_up,
    'gift_02': UntitledUI.gift_02,
    'check_circle': UntitledUI.check_circle,
    'clock_stopwatch': UntitledUI.clock_stopwatch,
    'x_close': UntitledUI.x_close,
    'download_01': UntitledUI.download_01,
    'heart': UntitledUI.heart,
    'lock_02': UntitledUI.lock_02,
    'file_search_02': UntitledUI.file_search_02,
    'settings_02': UntitledUI.settings_02,
    'share_02': UntitledUI.share_02,
    'star_02': UntitledUI.star_02,
    'upload_02': UntitledUI.upload_02,
  };

  /// Category icons used by the news-center widgets (NewsPill / NewsCard).
  static const Map<String, IconData> newsCategoryIcons = {
    'alert-triangle': UntitledUI.alert_triangle,
    'file-06': UntitledUI.file_06,
    'tag-01': UntitledUI.tag_01,
  };

  static List<IconData> get icons => namedIcons.values.toList();

  static String iconName(IconData icon) => namedIcons.entries
      .firstWhere(
        (entry) => entry.value == icon,
        orElse: () => const MapEntry('unknown', UntitledUI.activity),
      )
      .key;

  /// Round striped-flag placeholder for country-icon slots in use-cases.
  /// [axis] is the direction the stripes are laid out in.
  static Widget placeholderFlag(List<Color> stripes, {Axis axis = Axis.vertical}) {
    assert(stripes.isNotEmpty, 'placeholderFlag needs at least one stripe color');
    return ClipOval(
      child: Flex(
        direction: axis,
        children: [
          for (final color in stripes)
            Expanded(
              child: ColoredBox(color: color, child: const SizedBox.expand()),
            ),
        ],
      ),
    );
  }
}
