import 'package:ds_well/src/components/text/ds_text_style.dart';
import 'package:flutter/widgets.dart';

class const DsPickerTheme({
  final DsTextStyle? style,
});

class DsPickerThemeEffective({
  required final DsTextStyle style,
}) {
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
