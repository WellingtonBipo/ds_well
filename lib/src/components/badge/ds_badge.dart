// ignore_for_file: avoid_multiple_declarations_per_line

import 'package:material_ui/material_ui.dart';

import 'package:ds_well/src/components/text/ds_text.dart';
import 'package:ds_well/src/components/text/ds_text_style.dart';
import 'package:ds_well/src/theme/ds_theme.dart';

class DsBadge extends StatelessWidget {
  const DsBadge({
    this.text,
    this.child,
    this.textScaler,
    DSBadgePosition? position,
    this.offset,
    this.textColor,
    this.backgroundColor,
    super.key,
    this.padding,
  }) : position = position ?? DSBadgePosition.topRight;

  const factory DsBadge.alertCount(int i) = _DsBadgeAlertCount;

  final String? text;
  final TextScaler? textScaler;
  final Widget? child;
  final DSBadgePosition position;
  final Offset? offset;
  final Color? backgroundColor;
  final Color? textColor;
  final EdgeInsets? padding;

  static const _badgeTextStyle = DsTextStyle.caption2;

  Size _size(BuildContext context, String text) {
    final textSize = _badgeTextStyle.textWidgetSize(
      context,
      text: text,
      textScaler: textScaler,
    );

    var badgeHeight = textSize.height + 4;
    var badgeWidth = textSize.width + 10;
    if (badgeWidth < badgeHeight) badgeWidth = badgeHeight;
    if (padding != null) {
      badgeWidth += 2 * padding!.horizontal;
      badgeHeight += 2 * padding!.vertical;
    }
    return Size(badgeWidth, badgeHeight);
  }

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    if (text == null) return child ?? const SizedBox.shrink();
    final theme = DsTheme.of(context);
    final size = _size(context, text);
    final background = backgroundColor ?? theme.colors.background.secondary;

    final badge = Container(
      width: size.width,
      height: size.height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(100),
      ),
      child: DsText(
        text,
        textScaleFactor: 1,
        style: _badgeTextStyle,
        color: textColor ?? theme.components.text.foregroundOn(background),
      ),
    );
    final halfHeight = -(size.height / 2);
    final halfWidth = -(size.width / 2);
    final x = offset?.dx ?? 0;
    final y = offset?.dy ?? 0;
    AlignmentGeometry alignment = AlignmentDirectional.topStart;
    double? left, top, right, bottom;
    switch (position) {
      case DSBadgePosition.topCenter:
        alignment = Alignment.topCenter;
        top = halfHeight + y;
        break;
      case DSBadgePosition.topLeft:
        left = halfWidth + x;
        top = halfHeight + y;
        break;
      case DSBadgePosition.topRight:
        right = halfWidth + x;
        top = halfHeight + y;
        break;
      case DSBadgePosition.bottomCenter:
        alignment = Alignment.bottomCenter;
        bottom = halfHeight + y;
        break;
      case DSBadgePosition.bottomLeft:
        left = halfWidth + x;
        bottom = halfHeight + y;
        break;
      case DSBadgePosition.bottomRight:
        right = halfWidth + x;
        bottom = halfHeight + y;
        break;
    }
    if (child == null) return badge;
    return Stack(
      clipBehavior: Clip.none,
      alignment: alignment,
      children: [
        child!,
        Positioned(
          left: left,
          top: top,
          right: right,
          bottom: bottom,
          child: badge,
        ),
      ],
    );
  }
}

enum DSBadgePosition {
  topCenter,
  topLeft,
  topRight,
  bottomCenter,
  bottomLeft,
  bottomRight,
}

class const _DsBadgeAlertCount(final int count) extends DsBadge {
  String? get _text => count > 00
      ? '+99'
      : count <= 0
      ? null
      : count.toString();

  @override
  Widget build(BuildContext context) {
    return DsBadge(
      text: _text,
      backgroundColor: DsTheme.of(context).colors.alert,
      child: Icon(
        Icons.notifications,
        color: DsTheme.of(context).components.iconButton.color,
      ),
    );
  }
}

@DsThemePreview(group: 'DsBadge')
WidgetBuilder dsBadgePreview() =>
    (context) => Column(
      spacing: 20,
      children: [
        DsBadge(
          text: 'Badge',
          child: DsText('Text', style: .title3),
        ),
        DsBadge.alertCount(0),
        DsBadge.alertCount(1),
        DsBadge.alertCount(100),
      ],
    );
