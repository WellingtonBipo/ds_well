import 'package:ds_well/src/components/picker/ds_picker.dart';
import 'package:ds_well/src/components/text/ds_text.dart';
import 'package:ds_well/src/components/text/ds_text_style.dart';
import 'package:ds_well/src/theme/ds_theme.dart';
import 'package:flutter/widgets.dart';

class DsDatePicker extends StatelessWidget {
  DsDatePicker({
    DateTime? initialDate,
    int? startYear,
    int? endYear,
    this.onChange,
    this.onTapItem,
    this.layout = .dmy,
    super.key,
  }) : initialDate = initialDate ?? DateTime.now().copyWith(isUtc: true),
       startYear = startYear ?? DateTime.now().copyWith(isUtc: true).year - 10,
       endYear = endYear ?? DateTime.now().copyWith(isUtc: true).year + 10;

  final DateTime initialDate;
  final int startYear;
  final int endYear;
  final DsThemeDateLayout layout;
  final void Function(({int year, int month, int day}) date)? onChange;
  final void Function(({int year, int month, int day}) date)? onTapItem;
  late final date = [initialDate.year, initialDate.month, initialDate.day];

  void _onChangeDate({
    int? year,
    int? month,
    int? day,
  }) {
    if (year != null) date[0] = year;
    if (month != null) date[1] = month;
    if (day != null) date[2] = day;
    onChange?.call((year: date[0], month: date[1], day: date[2]));
  }

  void _onTapItem({
    int? year,
    int? month,
    int? day,
  }) {
    if (year != null) date[0] = year;
    if (month != null) date[1] = month;
    if (day != null) date[2] = day;
    onTapItem?.call((year: date[0], month: date[1], day: date[2]));
  }

  @override
  Widget build(BuildContext context) {
    final configs = _getConfigs(context);
    return Row(
      children: [
        for (final config in configs)
          Expanded(
            child: Column(
              children: [
                DsText(
                  config.name,
                  style: DsTextStyle.subHeadline,
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: DsPicker(
                    looping: true,
                    initialValueIdx: config.initialValueIdx,
                    onTapItem: (e, i) => config.onTapItem(e),
                    onChange: (e, i) => config.onChange(e),
                    items: config.items,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  List<_AppPickerConfig> _getConfigs(BuildContext context) {
    final (year, month, day) = _getDateConfig(context);
    return switch (layout) {
      .ymd => [year, month, day],
      .ydm => [year, day, month],
      .dmy => [day, month, year],
      .mdy => [month, day, year],
      .dym => [day, year, month],
      .myd => [month, year, day],
    };
  }

  (
    _AppPickerConfig year,
    _AppPickerConfig month,
    _AppPickerConfig day,
  )
  _getDateConfig(BuildContext context) {
    // final tr = context.tr.dialogs;
    final tr = DsTheme.of(context).components.datePicker;
    final yearRange = (endYear - startYear).abs();
    const monthRange = 12;
    const dayRange = 31;
    return (
      _AppPickerConfig(
        name: tr.year,
        initialValueIdx: initialDate.year - startYear,
        onChange: (item) => _onChangeDate(year: int.parse(item)),
        onTapItem: (item) => _onTapItem(year: int.parse(item)),
        items: [for (var i = 0; i < yearRange; i++) '${startYear + i}'],
      ),
      _AppPickerConfig(
        name: tr.month,
        initialValueIdx: initialDate.month - 1,
        onChange: (item) => _onChangeDate(month: int.parse(item)),
        onTapItem: (item) => _onTapItem(month: int.parse(item)),
        items: [for (var i = 0; i < monthRange; i++) '${i + 1}'],
      ),
      _AppPickerConfig(
        name: tr.day,
        initialValueIdx: initialDate.day - 1,
        onChange: (item) => _onChangeDate(day: int.parse(item)),
        onTapItem: (item) => _onTapItem(day: int.parse(item)),
        items: [for (var i = 0; i < dayRange; i++) '${i + 1}'],
      ),
    );
  }
}

class _AppPickerConfig {
  _AppPickerConfig({
    required this.name,
    required this.initialValueIdx,
    required this.onChange,
    required this.onTapItem,
    required this.items,
  });

  final String name;
  final int initialValueIdx;
  final void Function(String) onTapItem;
  final void Function(String) onChange;
  final List<String> items;
}

final class DsDatePickerTranslations {
  const DsDatePickerTranslations({
    required this.dayText,
    required this.monthText,
    required this.yearText,
  });
  final String dayText;
  final String monthText;
  final String yearText;
}

enum DsThemeDateLayout { ymd, ydm, dmy, dym, mdy, myd }

extension DsDatePickerDateTimeExtension on DateTime {
  ({int day, int month, int year}) toRecord() =>
      (year: year, month: month, day: day);
}

extension DsDatePickerDateRecordExtension on ({int day, int month, int year}) {
  DateTime toDateTime() => DateTime(year, month, day);
}

@DsThemePreview(group: 'DsDatePicker')
Widget dsDatePickerPreview() {
  return SizedBox(
    height: 200,
    child: DsDatePicker(),
  );
}
