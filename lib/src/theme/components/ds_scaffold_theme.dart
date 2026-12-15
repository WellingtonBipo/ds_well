import 'package:ds_well/src/components/button/ds_button.dart';
import 'package:ds_well/src/components/text/ds_text_style.dart';
import 'package:ds_well/src/theme/components/ds_text_theme.dart';
import 'package:ds_well/src/theme/ds_color_grades.dart';
import 'package:flutter/widgets.dart';

class const DsScaffoldTheme({
  final Color? appBarBackground,
  final DsTextStyle? appBarTextStyle,
  final Color? appBarTextColor,
  final ColorGrades? background,
  final bool? ignoreTap,
  final DsScaffoldLoadingType? loadingType,
  final DsButtonType? bottomButtonTypeWhenLoading,
});

class DsScaffoldThemeEffective({
  required final Color appBarBackground,
  required final DsTextStyle appBarTextStyle,
  required final Color appBarTextColor,
  required final ColorGradesEffective _background,
  final bool ignoreTap = true,
  final DsScaffoldLoadingType loadingType = .bodyOverlay,
  final DsButtonType bottomButtonTypeWhenLoading = .filled,
}) {
  //
  static DsScaffoldThemeEffective defaults(
    ({Color brand1, Color? brand2, Brightness brightness}) configs,
  ) => DsScaffoldThemeEffective(
    appBarBackground: switch (configs.brightness) {
      .light => Color.fromARGB(0, 0, 0, 0),
      .dark => Color.fromARGB(0, 0, 0, 0),
    },
    appBarTextStyle: DsTextStyle.title1,
    appBarTextColor:
        DsTextThemeEffective.defaults[configs.brightness]!.grades.primary,
    background: backgroundK[configs.brightness]!,
  );

  DsScaffoldThemeEffective mergeWith(
    Brightness brightness,
    DsScaffoldTheme? other,
  ) => DsScaffoldThemeEffective(
    appBarBackground: other?.appBarBackground ?? appBarBackground,
    appBarTextStyle: other?.appBarTextStyle ?? appBarTextStyle,
    appBarTextColor: other?.appBarTextColor ?? appBarTextColor,
    background: background.mergeWith(brightness, other?.background),
    ignoreTap: other?.ignoreTap ?? ignoreTap,
    loadingType: other?.loadingType ?? loadingType,
    bottomButtonTypeWhenLoading:
        other?.bottomButtonTypeWhenLoading ?? bottomButtonTypeWhenLoading,
  );

  ColorGradesEffective get background => _background;

  static final backgroundK = {
    Brightness.light: ColorGradesEffective(
      primary: Color.fromARGB(255, 255, 255, 255),
      secondary: Color.fromARGB(255, 226, 226, 226),
      tertiary: Color.fromARGB(255, 215, 215, 215),
    ),
    Brightness.dark: ColorGradesEffective(
      primary: Color.fromARGB(255, 30, 30, 30),
      secondary: Color.fromARGB(255, 40, 40, 40),
      tertiary: Color.fromARGB(255, 55, 55, 55),
    ),
  };
}

enum DsScaffoldLoadingType {
  bodyOverlay,
  bodyReplace,
  bottomWidget,
  none,
}
