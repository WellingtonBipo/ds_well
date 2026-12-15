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
  Color? brand1,
  final Color? brand2,
  final DsThemeComponents? _components,
  final DsThemeGeneralColors? _colors,
}) {
  final Color brand1 = brand1 ?? brand1K;

  static const brand1K = Color.fromARGB(255, 0, 87, 157);

  static void setAppearance({
    required BuildContext context,
    Brightness? platformBrightness,
    DsThemeMode? mode,
  }) {
    context.findRootAncestorStateOfType<DsThemeWidgetState>()?._setAppearance(
      platformBrightness: platformBrightness,
      mode: mode,
    );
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
        ? context.findRootAncestorStateOfType<DsThemeWidgetState>()
        : context.findAncestorStateOfType<DsThemeWidgetState>();
    return themeWidget?._theme ??
        DsThemeEffective(
          brightness:
              WidgetsBinding.instance.platformDispatcher.platformBrightness,
        );
  }
}

class DsThemeEffective({
  final Brightness brightness = .light,
  final bool isSystemMode = false,
  final Color brand1 = DsTheme.brand1K,
  final Color? brand2,
  // ColorGradesEffective? background,
  DsThemeComponentsEffective? components,
  DsThemeGeneralColorsEffective? colors,
}) {
  this {
    final configs = (brand1: brand1, brand2: brand2, brightness: brightness);
    this.components =
        components ?? DsThemeComponentsEffective.defaults(configs);
    this.colors = colors ?? DsThemeGeneralColorsEffective.defaults(configs);
  }

  late final DsThemeComponentsEffective components;
  late final DsThemeGeneralColorsEffective colors;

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
      brand1: brand1 ?? this.brand1,
      brand2: brand2 ?? this.brand2,
      colors: colors ?? this.colors,
      components: components ?? this.components,
    );
  }

  DsThemeEffective mergeWith(DsTheme? other) => DsThemeEffective(
    isSystemMode: isSystemMode,
    brightness: brightness,
    components: components.mergeWith(brightness, other?._components),
    colors: colors.mergeWith(brightness, other?._colors),
  );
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
  final ColorGrades? background,
  final DsThemeColors? alert,
});

class DsThemeGeneralColorsEffective({
  required final ColorGradesEffective background,
  required final Color alert,
}) {
  //
  static DsThemeGeneralColorsEffective defaults(
    ({Color brand1, Color? brand2, Brightness brightness}) configs,
  ) => DsThemeGeneralColorsEffective(
    background: backgroundK[configs.brightness]!,
    alert: switch (configs.brightness) {
      .light => Color.fromARGB(255, 255, 0, 0),
      .dark => Color.fromARGB(255, 255, 0, 0),
    },
  );

  DsThemeGeneralColorsEffective mergeWith(
    Brightness brightness,
    DsThemeGeneralColors? other,
  ) => DsThemeGeneralColorsEffective(
    background: background.mergeWith(brightness, other?.background),
    alert: (other?.alert / brightness) ?? alert,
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
