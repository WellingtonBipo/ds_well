// ignore_for_file: overridden_fields

import 'package:ds_well/src/utils/color_extension.dart';
import 'package:flutter/widgets.dart';

class const DsLoadingTheme({
  final Color? color,
  final Color? overlayColor,
  final WidgetBuilder? builder,
});

class DsLoadingThemeEffective({
  @override required final Color color,
  @override required final Color overlayColor,
  @override final WidgetBuilder? builder,
}) extends DsLoadingTheme {
  //
  static DsLoadingThemeEffective defaults(
    ({Color brand1, Color? brand2, Brightness brightness}) configs,
  ) => switch (configs.brightness) {
    .light => .new(
      color: configs.brand2 ?? configs.brand1,
      overlayColor: const Color.fromARGB(150, 255, 255, 255),
    ),
    .dark => .new(
      color: (configs.brand2 ?? configs.brand1).changeTune(1.2),
      overlayColor: const Color.fromARGB(150, 0, 0, 0),
    ),
  };

  DsLoadingThemeEffective mergeWith(DsLoadingTheme? other) =>
      DsLoadingThemeEffective(
        color: other?.color ?? color,
        overlayColor: other?.overlayColor ?? overlayColor,
        builder: other?.builder ?? builder,
      );
}
