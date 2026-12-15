// ignore_for_file: overridden_fields

import 'dart:ui';

import 'package:ds_well/src/theme/components/ds_button_theme.dart';
import 'package:ds_well/src/theme/components/ds_check_box_theme.dart';
import 'package:ds_well/src/theme/components/ds_date_picker_theme.dart';
import 'package:ds_well/src/theme/components/ds_icon_button_theme.dart';
import 'package:ds_well/src/theme/components/ds_loading_theme.dart';
import 'package:ds_well/src/theme/components/ds_picker_theme.dart';
import 'package:ds_well/src/theme/components/ds_scaffold_theme.dart';
import 'package:ds_well/src/theme/components/ds_switch_theme.dart';
import 'package:ds_well/src/theme/components/ds_text_theme.dart';

export 'package:ds_well/src/theme/components/ds_button_theme.dart';
export 'package:ds_well/src/theme/components/ds_check_box_theme.dart';
export 'package:ds_well/src/theme/components/ds_date_picker_theme.dart';
export 'package:ds_well/src/theme/components/ds_icon_button_theme.dart';
export 'package:ds_well/src/theme/components/ds_loading_theme.dart';
export 'package:ds_well/src/theme/components/ds_picker_theme.dart';
export 'package:ds_well/src/theme/components/ds_scaffold_theme.dart';
export 'package:ds_well/src/theme/components/ds_switch_theme.dart';
export 'package:ds_well/src/theme/components/ds_text_theme.dart';

class const DsThemeComponents({
  final DsTextTheme text = const DsTextTheme(),
  final DsButtonTheme button = const DsButtonTheme(),
  final DsIconButtonTheme iconButton = const DsIconButtonTheme(),
  final DsSwitchTheme switchBtn = const DsSwitchTheme(),
  final DsLoadingTheme loading = const DsLoadingTheme(),
  final DsCheckBoxTheme checkBox = const DsCheckBoxTheme(),
  final DsPickerTheme picker = const DsPickerTheme(),
  final DsScaffoldTheme scaffold = const DsScaffoldTheme(),
  final DsDatePickerTheme datePicker = const DsDatePickerTheme(),
});

class const DsThemeComponentsEffective({
  @override required final DsTextThemeEffective text,
  @override required final DsButtonThemeEffective button,
  @override required final DsIconButtonThemeEffective iconButton,
  @override required final DsSwitchThemeEffective switchBtn,
  @override required final DsLoadingThemeEffective loading,
  @override required final DsCheckBoxThemeEffective checkBox,
  @override required final DsPickerThemeEffective picker,
  @override required final DsScaffoldThemeEffective scaffold,
  @override required final DsDatePickerThemeEffective datePicker,
}) extends DsThemeComponents {
  //
  static DsThemeComponentsEffective defaults(
    ({Color brand1, Color? brand2, Brightness brightness}) configs,
  ) => {
    for (final b in Brightness.values)
      b: DsThemeComponentsEffective(
        text: DsTextThemeEffective.defaults[b]!,
        button: DsButtonThemeEffective.defaults(configs),
        iconButton: DsIconButtonThemeEffective.defaults(configs),
        switchBtn: DsSwitchThemeEffective.defaults(configs),
        loading: DsLoadingThemeEffective.defaults(configs),
        checkBox: DsCheckBoxThemeEffective.defaults(configs),
        picker: DsPickerThemeEffective.defaults(configs),
        scaffold: DsScaffoldThemeEffective.defaults(configs),
        datePicker: DsDatePickerThemeEffective.defaults(configs),
      ),
  }[configs.brightness]!;

  DsThemeComponentsEffective mergeWith(
    Brightness brightness,
    DsThemeComponents? components,
  ) => DsThemeComponentsEffective(
    text: text.mergeWith(brightness, components?.text),
    button: button.mergeWith(components?.button),
    iconButton: iconButton.mergeWith(components?.iconButton),
    switchBtn: switchBtn.mergeWith(components?.switchBtn),
    loading: loading.mergeWith(components?.loading),
    checkBox: checkBox.mergeWith(components?.checkBox),
    picker: picker.mergeWith(components?.picker),
    scaffold: scaffold.mergeWith(brightness, components?.scaffold),
    datePicker: datePicker.mergeWith(components?.datePicker),
  );
}
