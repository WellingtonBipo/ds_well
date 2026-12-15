// ignore_for_file: overridden_fields

import 'package:ds_well/src/components/text/ds_text_style.dart';
import 'package:flutter/widgets.dart';

class const DsPickerTheme({
  final DsTextStyle? style,
});

class DsPickerThemeEffective({
  @override required final DsTextStyle style,
}) extends DsPickerTheme {
  //
  static DsPickerThemeEffective defaults(
    ({Color brand1, Color? brand2, Brightness brightness}) configs,
  ) => switch (configs.brightness) {
    .light => .new(
      style: DsTextStyle.callout,
    ),
    .dark => .new(
      style: DsTextStyle.callout,
    ),
  };

  DsPickerThemeEffective mergeWith(DsPickerTheme? other) =>
      DsPickerThemeEffective(
        style: other?.style ?? style,
      );
}
