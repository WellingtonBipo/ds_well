// ignore_for_file: overridden_fields

import 'package:ds_well/src/components/text/ds_text_style.dart';
import 'package:ds_well/src/theme/ds_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:utils_well/utils_well.dart';

class const DsTextTheme({
  final DsTextStyle? style,
  final ColorGrades? grades,
  final DsThemeColorsLuminance? foreground,
});

class DsTextThemeEffective({
  @override final DsThemeColorsLuminance? foreground,
  @override final DsTextStyle style = DsTextStyle.body,
  ColorGradesEffective? grades,
}) extends DsTextTheme {
  @override
  final ColorGradesEffective grades =
      grades ?? defaults[Brightness.light]!.grades;

  static final defaults = {
    Brightness.light: DsTextThemeEffective(
      style: DsTextStyle.body,
      foreground: _foregroundK,
      grades: const ColorGradesEffective(
        primary: Color.fromARGB(255, 33, 33, 33),
        secondary: Color.fromARGB(255, 67, 67, 67),
        tertiary: Color.fromARGB(255, 86, 86, 86),
      ),
    ),
    Brightness.dark: DsTextThemeEffective(
      style: DsTextStyle.body,
      foreground: _foregroundK,
      grades: const ColorGradesEffective(
        primary: Color.fromARGB(255, 236, 236, 236),
        secondary: Color.fromARGB(255, 214, 214, 214),
        tertiary: Color.fromARGB(255, 196, 196, 196),
      ),
    ),
  };

  DsTextThemeEffective mergeWith(Brightness brightness, DsTextTheme? other) =>
      DsTextThemeEffective(
        style: other?.style ?? style,
        foreground: other?.foreground ?? foreground,
        grades: grades.mergeWith(brightness, other?.grades),
      );

  Color foregroundOn(Color v) => v.computeLuminance().let(
    (e) => (foreground?.values ?? _foregroundK.values)._byBrightness(e)!,
  );
}

DsThemeColorsLuminance get _foregroundK => DsThemeColorsLuminance({
  0: Color.fromARGB(255, 236, 236, 236),
  1: Color.fromARGB(255, 33, 33, 33),
});

extension on Map<double, Color> {
  Color? _byBrightness(double e) {
    if (isEmpty) return null;
    double? closestValue;
    for (final v in keys) {
      if (closestValue == null || (v - e).abs() < (closestValue - e).abs()) {
        closestValue = v;
      }
    }
    if (closestValue == null) return null;
    return this[closestValue];
  }
}
