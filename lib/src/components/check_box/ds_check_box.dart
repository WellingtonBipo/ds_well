import 'package:ds_well/src/theme/ds_theme.dart';
import 'package:ds_well/src/utils/color_extension.dart';
import 'package:material_ui/material_ui.dart'
    show Checkbox, VisualDensity, Material;
import 'package:flutter/widgets.dart';

export 'package:ds_well/src/theme/components/ds_check_box_theme.dart';

class DsCheckBox extends StatelessWidget {
  const DsCheckBox({
    this.value,
    this.onChanged,
    super.key,
  });

  final bool? value;
  final void Function(bool? e)? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = DsTheme.of(context);
    final isActive = onChanged != null;
    final background = theme.colors.background;
    return Material(
      color: Color.fromARGB(0, 0, 0, 0),
      child: Checkbox(
        value: value,
        tristate: true,
        onChanged: onChanged?.call,
        activeColor: isActive
            ? theme.components.checkBox.active
            : switch (theme.brightness) {
                .light => background.tertiary.changeTune(0.8),
                .dark => background.tertiary.changeTune(1.8),
              },
        checkColor: theme.components.checkBox.check ?? background.primary,
        visualDensity: VisualDensity(
          horizontal: VisualDensity.minimumDensity,
          vertical: VisualDensity.minimumDensity,
        ),
        side: BorderSide(
          width: 1.6,
          color: !isActive
              ? background.tertiary
              : switch (theme.brightness) {
                  .light => background.tertiary.changeTune(0.6),
                  .dark => background.tertiary.changeTune(3),
                },
        ),
      ),
    );
  }
}

@DsThemePreview(group: 'DsCheckBox')
Widget dsCheckBoxPreview() {
  bool? value = true;
  return StatefulBuilder(
    builder: (context, setState) {
      return Row(
        spacing: 20,
        mainAxisAlignment: .center,
        children: [
          DsCheckBox(value: value),
          DsCheckBox(value: value, onChanged: (e) => setState(() => value = e)),
        ],
      );
    },
  );
}
