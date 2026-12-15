import 'package:ds_well/src/components/icon_button/ds_icon.dart';
import 'package:ds_well/src/theme/ds_theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoButton;
import 'package:material_ui/material_ui.dart'
    show Icons, CircularProgressIndicator;
import 'package:flutter/widgets.dart';
import 'package:utils_well/utils_well.dart';

class const DsIconButton({
  required final IconData icon,
  final VoidCallback? onTap,
  final Color? color,
  final double? size,
  final EdgeInsets? padding,
  DsIconButtonState? state,
  super.key,
}) extends StatelessWidget {
  this : state = state ?? .enabled;

  final DsIconButtonState state;

  static Size totalSize(
    BuildContext context, {
    double? size,
    EdgeInsets? padding,
  }) => DsTheme.of(context).components.iconButton.let(
    (e) {
      final p = padding ?? e.padding;
      return Size(
        p.left + (size ?? e.size) + p.right,
        p.top + (size ?? e.size) + p.bottom,
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final theme = DsTheme.of(context).components.iconButton;
    final color = this.color ?? theme.color;
    final size = this.size ?? theme.size;
    final padding = this.padding ?? theme.padding;
    return CupertinoButton(
      onPressed: state != .enabled ? null : () => onTap?.call(),
      padding: padding,
      sizeStyle: .small,
      alignment: .center,
      child: state == .loading
          ? () {
              final s = size * 0.75;
              return Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                child: SizedBox.square(
                  dimension: s,
                  child: CircularProgressIndicator(
                    strokeWidth: s * .13,
                    color: color,
                  ),
                ),
              );
            }()
          : DsIcon(
              icon,
              color: (state == .enabled ? color : color.withAlpha(100)),
              size: size,
              applyTextScaling: false,
            ),
    );
  }
}

enum DsIconButtonState { enabled, disabled, loading }

@DsThemePreview(group: 'DsIconButton')
Widget dsIconButtonPreview() {
  final icon = Icons.flutter_dash;
  return Column(
    spacing: 5,
    children: [
      Row(
        spacing: 5,
        mainAxisAlignment: .center,
        children: [
          DsIconButton(icon: icon, size: 15),
          DsIconButton(icon: icon),
          DsIconButton(icon: icon, size: 30),
        ],
      ),
      Row(
        spacing: 5,
        mainAxisAlignment: .center,
        children: [
          DsIconButton(icon: icon, size: 15, state: .disabled),
          DsIconButton(icon: icon, state: .disabled),
          DsIconButton(icon: icon, size: 30, state: .disabled),
        ],
      ),
      Row(
        spacing: 5,
        mainAxisAlignment: .center,
        children: [
          DsIconButton(icon: icon, size: 15, state: .loading),
          DsIconButton(icon: icon, state: .loading),
          DsIconButton(icon: icon, size: 30, state: .loading),
        ],
      ),
    ],
  );
}
