// ignore_for_file: overridden_fields

import 'package:ds_well/src/utils/color_extension.dart';
import 'package:flutter/widgets.dart';

class const DsIconButtonTheme({
  final Color? color,
  final double? size,
  final EdgeInsets? padding,
});

class DsIconButtonThemeEffective({
  @override required final Color color,
  @override final double size = 22,
  @override final EdgeInsets padding = const EdgeInsets.all(14),
}) extends DsIconButtonTheme {
  //
  static DsIconButtonThemeEffective defaults(
    ({Color brand1, Color? brand2, Brightness brightness}) configs,
  ) => .new(
    color: switch (configs.brightness) {
      .light => (configs.brand2 ?? configs.brand1),
      .dark => (configs.brand2 ?? configs.brand1).changeTune(1.2),
    },
  );

  DsIconButtonThemeEffective mergeWith(DsIconButtonTheme? other) =>
      DsIconButtonThemeEffective(
        color: other?.color ?? color,
        size: other?.size ?? size,
        padding: other?.padding ?? padding,
      );
}
