// ignore_for_file: overridden_fields

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utils_well/utils_well.dart';

import 'package:ds_well/src/components/loading/ds_loading.dart';
import 'package:ds_well/src/theme/components/ds_components.dart';
import 'package:ds_well/src/theme/ds_color_grades.dart';

export 'package:ds_well/src/theme/components/ds_components.dart';
export 'package:ds_well/src/theme/ds_color_grades.dart';
export 'package:ds_well/src/theme/ds_theme_preview.dart';

part 'ds_theme_widget.dart';

class DsTheme({
  final DsThemeGeneralColors? colors,
  final DsThemeComponents? components,
}) {
  static const brand1K = Color.fromARGB(255, 0, 87, 157);

  static void setAppearance({
    required BuildContext context,
    DsThemeMode? mode,
    bool root = true,
  }) {
    final state = root
        ? context.findRootAncestorStateOfType<_DsThemeWidgetState>()
        : context.findAncestorStateOfType<_DsThemeWidgetState>();
    if (mode != null) state?._notifier._setMode(mode);
  }

  static DsThemeEffective of(
    BuildContext context, {
    bool listen = true,
    bool root = false,
  }) {
    listen
        ? context.dependOnInheritedWidgetOfExactType<_InheritedNotifier>()
        : context.getInheritedWidgetOfExactType<_InheritedNotifier>();
    final themeWidget = root
        ? context.findRootAncestorStateOfType<_DsThemeWidgetState>()
        : context.findAncestorStateOfType<_DsThemeWidgetState>();
    assert(themeWidget != null, 'DsThemeWidget not found in the widget tree');
    return themeWidget?._notifier._theme ??
        DsThemeEffective(
          brightness:
              WidgetsBinding.instance.platformDispatcher.platformBrightness,
        );
  }
}

class DsThemeEffective({
  final Brightness brightness = .light,
  final bool isSystemMode = false,
  DsThemeComponentsEffective? components,
  DsThemeGeneralColorsEffective? colors,
}) extends DsTheme {
  this {
    this.colors = colors ?? DsThemeGeneralColorsEffective.defaults(brightness);
    _configs = (
      brand1: this.colors.brand1,
      brand2: this.colors.brand2,
      brightness: brightness,
    );
    this.components =
        components ?? DsThemeComponentsEffective.defaults(_configs);
  }

  @override
  late final DsThemeComponentsEffective components;

  @override
  late final DsThemeGeneralColorsEffective colors;

  late final ({Color brand1, Color? brand2, Brightness brightness}) _configs;

  DsThemeEffective copyWith({
    bool? isSystemMode,
    Brightness? brightness,
    Color? brand1,
    Color? brand2,
    ColorGradesEffective? background,
    DsThemeComponentsEffective? components,
    DsThemeGeneralColorsEffective? colors,
  }) {
    return DsThemeEffective(
      brightness: brightness ?? this.brightness,
      isSystemMode: isSystemMode ?? this.isSystemMode,
      colors: colors ?? this.colors,
      components: components ?? this.components,
    );
  }

  DsThemeEffective mergeWith(DsTheme? other) {
    return DsThemeEffective(
      isSystemMode: isSystemMode,
      brightness: brightness,
      colors: colors.mergeWith(brightness, other?.colors),
      components: components.mergeWith(brightness, other?.components),
    );
  }
}

class const DsThemeColors({
  final Color? light,
  final Color? dark,
}) {
  const new all(Color? light) : this(light: light, dark: light);
}

class const DsThemeColorsLuminance([
  final Map<double, Color> values = const {},
]) {
  static DsThemeColorsLuminance all(Color? value) =>
      DsThemeColorsLuminance({1: ?value});
}

extension DsThemeColorsExt on DsThemeColors? {
  Color? byBrightness(Brightness brightness) => this / brightness;

  Color? operator /(Brightness brightness) => switch (brightness) {
    Brightness.light => this?.light,
    Brightness.dark => this?.dark,
  };
}

enum DsThemeMode { system, light, dark }

extension DsThemeModeExt on DsThemeMode? {
  bool get isSystem => this == .system;
}

class DsThemeGeneralColors({
  final Color? brand1,
  final Color? brand2,
  final ColorGrades? background,
  final DsThemeColors? _alert,
}) {
  Color? get alert => null;
}

class DsThemeGeneralColorsEffective({
  @override required final ColorGradesEffective background,
  @override required final Color alert,
  @override required final Color brand1,
  @override required final Color? brand2,
}) extends DsThemeGeneralColors {
  //
  static DsThemeGeneralColorsEffective defaults(Brightness brightness) =>
      DsThemeGeneralColorsEffective(
        brand1: DsTheme.brand1K,
        brand2: null,
        background: backgroundK[brightness]!,
        alert: switch (brightness) {
          .light => Color.fromARGB(255, 255, 0, 0),
          .dark => Color.fromARGB(255, 255, 0, 0),
        },
      );

  DsThemeGeneralColorsEffective mergeWith(
    Brightness brightness,
    DsThemeGeneralColors? other,
  ) => DsThemeGeneralColorsEffective(
    brand1: other?.brand1 ?? brand1,
    brand2: other?.brand2 ?? brand2,
    background: background.mergeWith(brightness, other?.background),
    alert: (other?._alert / brightness) ?? other?.alert ?? alert,
  );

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
