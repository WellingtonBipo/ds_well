import 'package:ds_well/src/components/icon_button/ds_icon.dart';
import 'package:ds_well/src/theme/ds_theme.dart';
import 'package:ds_well/src/theme/ds_theme_preview.dart';
import 'package:flutter/cupertino.dart' show CupertinoButton;
import 'package:flutter/material.dart' show Icons, CircularProgressIndicator;
import 'package:flutter/widgets.dart';

class DsIconButton extends StatelessWidget {
  const DsIconButton({
    required this.icon,
    this.onTap,
    this.color,
    double? size,
    DsIconButtonState? state,
    EdgeInsets? padding,
    super.key,
  }) : size = size ?? 22,
       padding = padding ?? const .all(20),
       state = state ?? .enabled;

  final IconData icon;
  final double size;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color? color;
  final DsIconButtonState state;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      onPressed: state != .enabled ? null : () => onTap?.call(),
      padding: padding,
      sizeStyle: .small,
      alignment: .center,
      child: state == .loading
          ? SizedBox.square(
              dimension: size * 0.75,
              child: CircularProgressIndicator(
                strokeWidth: 1.75,
                color: DsTheme.of(context).brand1,
              ),
            )
          : DsIcon(
              icon,
              color:
                  color ??
                  (state == .enabled
                      ? DsTheme.of(context).brand1
                      : DsTheme.of(context).brand1.withAlpha(100)),
              size: size,
              applyTextScaling: false,
            ),
    );
  }
}

enum DsIconButtonState { enabled, disabled, loading }

@DsThemePreview(group: 'DsIconButton')
Widget preview() {
  final icon = Icons.flutter_dash;
  return Column(
    children: [
      Row(
        mainAxisAlignment: .center,
        children: [
          DsIconButton(icon: icon, state: .enabled),
          DsIconButton(icon: icon, state: .disabled),
          DsIconButton(icon: icon, state: .loading),
        ],
      ),
      Row(
        mainAxisAlignment: .center,
        children: [
          DsIconButton(icon: icon, size: 15),
          DsIconButton(icon: icon),
          DsIconButton(icon: icon, size: 30),
        ],
      ),
    ],
  );
}
