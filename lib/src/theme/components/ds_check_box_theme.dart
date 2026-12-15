// ignore_for_file: overridden_fields

import 'package:ds_well/src/utils/color_extension.dart';
import 'package:flutter/widgets.dart';

class const DsCheckBoxTheme({
  final Color? active,
  final Color? check,
  final Color? border,
});

class DsCheckBoxThemeEffective({
  @override required final Color active,
  @override final Color? check,
  @override required final Color border,
}) extends DsCheckBoxTheme {
  //
  static DsCheckBoxThemeEffective defaults(
    ({Color brand1, Color? brand2, Brightness brightness}) configs,
  ) => switch (configs.brightness) {
    .light => .new(
      active: configs.brand2 ?? configs.brand1,
      border: const Color.fromARGB(255, 167, 13, 13),
    ),
    .dark => .new(
      active: (configs.brand2 ?? configs.brand1).changeTune(1.2),
      border: const Color.fromARGB(255, 33, 33, 33),
    ),
  };

  DsCheckBoxThemeEffective mergeWith(DsCheckBoxTheme? other) =>
      DsCheckBoxThemeEffective(
        active: other?.active ?? active,
        check: other?.check ?? check,
        border: other?.border ?? border,
      );
}
