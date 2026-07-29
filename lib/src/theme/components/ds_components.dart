import 'dart:ui';

import 'package:ds_well/src/theme/components/ds_check_box_theme.dart';
import 'package:ds_well/src/theme/components/ds_loading_theme.dart';
import 'package:ds_well/src/theme/components/ds_picker_theme_effective.dart';
import 'package:ds_well/src/theme/components/ds_switch_theme.dart';
import 'package:ds_well/src/theme/components/ds_text_theme.dart';
import 'package:ds_well/src/theme/components/ds_button_theme.dart';

export 'package:ds_well/src/theme/components/ds_check_box_theme.dart';
export 'package:ds_well/src/theme/components/ds_loading_theme.dart';
export 'package:ds_well/src/theme/components/ds_picker_theme_effective.dart';
export 'package:ds_well/src/theme/components/ds_switch_theme.dart';
export 'package:ds_well/src/theme/components/ds_text_theme.dart';
export 'package:ds_well/src/theme/components/ds_button_theme.dart';

class const DsThemeComponents({
  final DsTextTheme text = const DsTextTheme(),
  final DsButtonTheme button = const DsButtonTheme(),
  final DsSwitchTheme switchBtn = const DsSwitchTheme(),
  final DsLoadingTheme loading = const DsLoadingTheme(),
  final DsCheckBoxTheme checkBox = const DsCheckBoxTheme(),
  final DsPickerTheme picker = const DsPickerTheme(),
});

class const DsThemeComponentsEffective({
  required final DsTextThemeEffective text,
  required final DsButtonThemeEffective button,
  required final DsSwitchThemeEffective switchBtn,
  required final DsLoadingThemeEffective loading,
  required final DsCheckBoxThemeEffective checkBox,
  required final DsPickerThemeEffective picker,
}) {
  //
  static DsThemeComponentsEffective defaults(
    ({Color brand1, Color? brand2, Brightness brightness}) configs,
  ) => {
    for (final b in Brightness.values)
      b: DsThemeComponentsEffective(
        text: DsTextThemeEffective.defaults[b]!,
        button: DsButtonThemeEffective.defaults(configs),
        switchBtn: DsSwitchThemeEffective.defaults(configs),
        loading: DsLoadingThemeEffective.defaults(configs),
        checkBox: DsCheckBoxThemeEffective.defaults(configs),
        picker: DsPickerThemeEffective.defaults(configs),
      ),
  }[configs.brightness]!;

  DsThemeComponentsEffective mergeWith(
    Brightness brightness,
    DsThemeComponents? components,
  ) => DsThemeComponentsEffective(
    text: text.mergeWith(brightness, components?.text),
    button: button.mergeWith(components?.button),
    switchBtn: switchBtn.mergeWith(components?.switchBtn),
    loading: loading.mergeWith(components?.loading),
    checkBox: checkBox.mergeWith(components?.checkBox),
    picker: picker.mergeWith(components?.picker),
  );
}
