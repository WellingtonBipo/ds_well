// ignore_for_file: overridden_fields

import 'package:ds_well/src/components/button/ds_button.dart';
import 'package:ds_well/src/components/text/ds_text_style.dart';
import 'package:ds_well/src/theme/components/ds_text_theme.dart';
import 'package:flutter/widgets.dart';

class const DsScaffoldTheme({
  final Color? appBarBackground,
  final DsTextStyle? appBarTextStyle,
  final Color? appBarTextColor,
  final bool? ignoreTap,
  final DsScaffoldLoadingType? loadingType,
  final DsButtonType? bottomButtonTypeWhenLoading,
});

class DsScaffoldThemeEffective({
  @override required final Color appBarBackground,
  @override required final DsTextStyle appBarTextStyle,
  @override required final Color appBarTextColor,
  @override final bool ignoreTap = true,
  @override final DsScaffoldLoadingType loadingType = .bodyOverlay,
  @override final DsButtonType bottomButtonTypeWhenLoading = .filled,
}) extends DsScaffoldTheme {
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
  );

  DsScaffoldThemeEffective mergeWith(
    Brightness brightness,
    DsScaffoldTheme? other,
  ) => DsScaffoldThemeEffective(
    appBarBackground: other?.appBarBackground ?? appBarBackground,
    appBarTextStyle: other?.appBarTextStyle ?? appBarTextStyle,
    appBarTextColor: other?.appBarTextColor ?? appBarTextColor,
    ignoreTap: other?.ignoreTap ?? ignoreTap,
    loadingType: other?.loadingType ?? loadingType,
    bottomButtonTypeWhenLoading:
        other?.bottomButtonTypeWhenLoading ?? bottomButtonTypeWhenLoading,
  );
}

enum DsScaffoldLoadingType {
  bodyOverlay,
  bodyReplace,
  bottomWidget,
  none,
}
