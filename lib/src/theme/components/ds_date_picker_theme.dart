import 'package:flutter/widgets.dart';
import 'package:ds_well/src/components/date_picker/ds_date_picker.dart'
    show DsThemeDateLayout;

class const DsDatePickerTheme({
  final String? year,
  final String? month,
  final String? day,
  final DsThemeDateLayout? layout,
});

class const DsDatePickerThemeEffective({
  required final String year,
  required final String month,
  required final String day,
  required final DsThemeDateLayout layout,
}) {
  static DsDatePickerThemeEffective defaults(
    ({Color brand1, Color? brand2, Brightness brightness}) configs,
  ) {
    return DsDatePickerThemeEffective(
      year: 'Year',
      month: 'Month',
      day: 'Day',
      layout: DsThemeDateLayout.ymd,
    );
  }

  DsDatePickerThemeEffective mergeWith(DsDatePickerTheme? other) =>
      DsDatePickerThemeEffective(
        year: other?.year ?? year,
        month: other?.month ?? month,
        day: other?.day ?? day,
        layout: other?.layout ?? layout,
      );
}
