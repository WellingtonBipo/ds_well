import 'package:ds_well/src/components/button/ds_button.dart';
import 'package:ds_well/src/theme/ds_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart'
    show Theme, CircularProgressIndicator;
import 'package:flutter/widgets.dart';

export 'package:ds_well/src/theme/components/ds_loading_theme.dart';

class DsLoading extends StatelessWidget {
  const DsLoading({super.key})
    : _child = null,
      _show = true,
      _backgroundColor = null;

  const DsLoading.overlay({
    this._child,
    this._show = true,
    this._backgroundColor,
    super.key,
  });

  final bool _show;
  final Color? _backgroundColor;
  final Widget? _child;

  static void show(bool show) => _loadingNotifier.value = show;

  @override
  Widget build(BuildContext context) {
    if (_child == null) return _show ? const _Loading() : const SizedBox();
    return Stack(
      children: [
        _child,
        if (_show)
          Positioned.fill(
            child: ColoredBox(
              color:
                  _backgroundColor ??
                  DsTheme.of(context).components.loading.overlayColor,
              child: _Loading(),
            ),
          ),
      ],
    );
  }
}

class const _Loading() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = DsTheme.of(context);
    final customLoading = theme.components.loading.builder;
    if (customLoading != null) return customLoading(context);
    return switch (Theme.of(context).platform) {
      .macOS || .iOS => CircularProgressIndicator.adaptive(
        backgroundColor: switch (theme.brightness) {
          .dark => Color.fromARGB(255, 148, 148, 148),
          .light => Color.fromARGB(255, 100, 100, 100),
        },
      ),
      _ => CircularProgressIndicator(
        color: DsTheme.of(context).components.loading.color,
      ),
    };
  }
}

ValueListenable<bool> get loadingNotifier => _loadingNotifier;
final _loadingNotifier = ValueNotifier(false);

@DsThemePreview(group: 'DsLoading')
Widget dsLoadingPreview() {
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: Column(
      spacing: 30,
      children: [
        DsLoading(),
        DsButton.filled(
          text: 'Show',
          expand: false,
          onTap: () async {
            DsLoading.show(true);
            await Future.delayed(const Duration(seconds: 3));
            DsLoading.show(false);
          },
        ),
      ],
    ),
  );
}
