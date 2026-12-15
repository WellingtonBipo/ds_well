// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'package:ds_well/ds_well.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widget_previews.dart';
import 'package:utils_well/utils_well.dart';

final class const DsThemePreview({
  final String? _group,
  super.name,
  final DsThemeMode? mode,
  final EdgeInsets? margin,
  final double? minWidth = minWidthK,
}) extends Preview {
  //
  static const minWidthK = 330.0;

  @override
  String get group => _group ?? super.group;

  @override
  String? get name {
    if (mode == null) return super.name;
    final n = super.name == null ? '' : '${super.name!} (';
    return '$n(Mode: ${mode!.name}${n.isEmpty ? '' : ')'})';
  }

  @override
  Preview transform() {
    final t = super.transform();
    final b = t.toBuilder();
    b.wrapper = _wrapper;
    return b.build();
  }

  Widget _wrapper(Widget child) {
    return Container(
      clipBehavior: .hardEdge,
      margin: margin ?? const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
      ),
      child: DsThemeWidget(
        mode: mode,
        builder: (context) {
          return _Layout(
            minWidth,
            MediaQuery //
                .sizeOf(context)
                .let((w) => Size(w.width - 100, w.height)),
            child: Container(
              width: minWidth,
              padding: const EdgeInsets.all(8),
              color: DsTheme.of(context).colors.background.primary,
              child: child,
            ),
          );
        },
      ),
    );
  }

  DsThemePreview copyWith({
    (String?,)? group,
    (String?,)? name,
    (DsThemeMode?,)? mode,
  }) {
    return DsThemePreview(
      group: group == null ? this.group : group.$1,
      name: name == null ? this.name : name.$1,
      mode: mode == null ? this.mode : mode.$1,
    );
  }
}

class const _Layout(
  final double? minWidth,
  final Size mediaQuerySize, {
  super.child,
}) extends SingleChildRenderObjectWidget {
  @override
  _RenderLayout createRenderObject(BuildContext context) =>
      _RenderLayout(minWidth, mediaQuerySize);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderLayout renderObject,
  ) {
    if (renderObject.mqSize == mediaQuerySize) return;
    renderObject.mqSize = mediaQuerySize;
    renderObject.markNeedsLayout();
  }
}

class _RenderLayout(final double? minWidth, this.mqSize)
    extends RenderShiftedBox {
  this : super(null);

  Size mqSize;

  @override
  void performLayout() {
    var constraints = this.constraints;
    var maxWidth = constraints.maxWidth;
    var maxHeight = constraints.maxHeight;

    if (child == null) return constraints.smallest.let((s) => size = s);

    final Size(width: w, height: h) = mqSize;
    final viewConstraints = BoxConstraints(
      maxWidth: minWidth ?? w,
      maxHeight: h,
    );
    final dryS = child!.getDryLayout(viewConstraints);

    if (!constraints.hasBoundedWidth) {
      maxWidth = dryS.width >= w ? w : dryS.width;
    }

    if (!constraints.hasBoundedHeight) {
      final childHeight = child!.getMaxIntrinsicHeight(dryS.width);
      maxHeight = childHeight.isInfinite ? h : childHeight;
    }

    constraints = BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight);

    child!.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(child!.size);
  }
}

@DsThemePreviewMulti(
  group: 'DsThemePreview',
  previews: [
    DsThemePreview(mode: .light),
    DsThemePreview(mode: .dark),
  ],
)
WidgetBuilder dsThemePreview() =>
    (context) => Column(
      mainAxisSize: .min,
      children: [
        DsThemeWidget(
          child: DsText('theme'),
        ),
        DsThemeWidget(
          mode: .light,
          child: DsText('theme light'),
        ),
        DsThemeWidget(
          mode: .dark,
          child: DsText('theme dark'),
        ),
        DsThemeWidget(
          theme: _changeTextTheme(darkRed: true),
          child: DsText('always primary red'),
        ),
        DsThemeWidget(
          theme: _changeTextTheme(),
          child: DsText('primary light red'),
        ),
      ],
    );

DsTheme _changeTextTheme({bool darkRed = false}) {
  final red = Color.fromARGB(255, 244, 67, 54);
  return DsTheme(
    components: DsThemeComponents(
      text: DsTextTheme(
        grades: ColorGrades(
          primary: DsThemeColors(
            light: red,
            dark: darkRed ? red : null,
          ),
        ),
      ),
    ),
  );
}

base class const DsThemePreviewMulti({
  final String? group,
  final List<DsThemePreview> _previews = previewsK,
}) extends MultiPreview {
  //
  static const previewsK = [
    DsThemePreview(mode: .light),
    DsThemePreview(mode: .dark),
  ];

  @override
  List<DsThemePreview> get previews {
    return _previews.mapToList(
      (e, i) => e.copyWith(
        group: (group,),
        mode: (null,),
      ),
    );
  }
}
