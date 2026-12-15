import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:utils_well/utils_well.dart';

import 'package:ds_well/src/components/button/ds_button.dart';
import 'package:ds_well/src/components/loading/ds_loading.dart';
import 'package:ds_well/src/components/scaffold/ds_app_bar.dart';
import 'package:ds_well/src/theme/ds_theme.dart';

export 'package:ds_well/src/components/scaffold/ds_app_bar.dart';
export 'package:ds_well/src/theme/components/ds_scaffold_theme.dart';

class const DsScaffold({
  final String? title,
  final DsAppBar? appBar,
  final List<Widget>? body,
  final DsScaffoldBottomWidget? bottomWidget,
  final LoadingListener? loading,
  final bool bodyScrollable = false,
  final MainAxisAlignment childrenAlignment = MainAxisAlignment.start,
  final DsScaffoldBodyPadding bodyPadding = kBodyPadding,
  super.key,
}) extends StatefulWidget {
  //
  static const kBodyPadding = DsScaffoldBodyPadding();

  @override
  State<DsScaffold> createState() => _DsScaffoldState();
}

class _DsScaffoldState extends State<DsScaffold> {
  final _bodyBottomPadding = ValueNotifier<double?>(null);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: .opaque,
      onTap: () => primaryFocus?.unfocus(),
      child: ColoredBox(
        color: DsTheme.of(context).background.primary,
        child: Column(
          children: [
            const _AppBar(),
            Expanded(
              child: _LoadingBuilder(
                child: Column(
                  children: [
                    const _Body(),
                    const _BottomWidget(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppBar extends StatelessWidget {
  const _AppBar();

  @override
  Widget build(BuildContext context) {
    final p = context.findAncestorStateOfType<_DsScaffoldState>()!;
    if (p.widget.appBar != null) return p.widget.appBar!;
    final title = p.widget.title;
    if (title == null) return const SizedBox.shrink();
    return DsAppBar(title: title);
  }
}

class const _Body() extends StatelessWidget {
  //
  EdgeInsets _padding(BuildContext context, _DsScaffoldState p) {
    final adaptPadding = p.widget.bodyPadding.removeBottom().toPadding(context);
    final addDevicePadding =
        p.widget.title == null &&
        p.widget.bodyPadding.paddingType != .onlyInnerPadding;
    return adaptPadding.copyWith(
      top: addDevicePadding
          ? adaptPadding.top + MediaQuery.paddingOf(context).top
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.findAncestorStateOfType<_DsScaffoldState>()!;
    WidgetBuilder body = (context) {
      Widget c = Column(
        mainAxisAlignment: p.widget.childrenAlignment,
        children: p.widget.body ?? [],
      );
      if (!p.widget.bodyScrollable) c = Expanded(child: c);
      return Padding(
        padding: p.widget.bodyScrollable ? .zero : _padding(context, p),
        child: Column(
          children: [
            c,
            _BodyBottomPadding(),
          ],
        ),
      );
    };
    if (p.widget.bodyScrollable) {
      final body2 = body;
      body = (context) => SingleChildScrollView(
        padding: _padding(context, p),
        child: body2(context),
      );
    }
    return Expanded(
      child: ValueListenableBuilder(
        valueListenable: p._bodyBottomPadding,
        builder: (context, height, child) => MediaQuery.removePadding(
          context: context,
          removeBottom: height != null,
          child: child!,
        ),
        child: Builder(builder: body),
      ),
    );
  }
}

class DsScaffoldBottomWidget {
  final Widget? Function(BuildContext context) builder;

  final bool removeMediaQueryPadding;

  final DsScaffoldBottomWidgetPadding padding;

  const DsScaffoldBottomWidget({
    required this.builder,
    this.removeMediaQueryPadding = true,
    this.padding = const DsScaffoldBottomWidgetPadding(),
  });

  DsScaffoldBottomWidget.standard({
    required String primaryText,
    VoidCallback? primaryOnTap,
    String? secondaryText,
    VoidCallback? secondaryOnTap,
  }) : this(
         builder: (_) => Column(
           spacing: 10,
           mainAxisSize: .min,
           children: [
             if (secondaryText != null)
               DsButton.outlined(
                 text: secondaryText,
                 onTap: secondaryOnTap,
               ),
             DsButton.filled(
               text: primaryText,
               onTap: primaryOnTap,
             ),
           ],
         ),
       );

  static LoadingListener? loadingListenerOf(BuildContext context) {
    return context.findAncestorWidgetOfExactType<_BottomWidget>()?.let(
      (_) => context.findAncestorWidgetOfExactType<DsScaffold>()?.loading,
    );
  }
}

class _BottomWidget extends StatelessWidget {
  const _BottomWidget();

  @override
  Widget build(BuildContext context) {
    final p = context.findAncestorStateOfType<_DsScaffoldState>();

    T setBodyBottomPadding<T>(double? height, T child) {
      addPostFrameCallback(
        () => p?._bodyBottomPadding.value = height,
      );
      return child;
    }

    final config = p?.widget.bottomWidget;
    if (config == null) return setBodyBottomPadding(null, SizedBox.shrink());

    return AdaptivePaddingWidget(
      padding: config.padding,
      removeMediaQueryPadding: config.removeMediaQueryPadding,
      usePaddingWhenNoChild: false,
      safeArea: .new(top: false),
      builder: (context) {
        final child = config.builder(context);
        if (child == null) return setBodyBottomPadding(null, null);

        final bodyBottomPadding = p?.widget.bodyPadding._bottom(context) ?? 0;
        final bottomWidgetTopPadding = config.padding._top(context);
        final finalBodyBottomPadding =
            bodyBottomPadding - bottomWidgetTopPadding;
        return setBodyBottomPadding(max(finalBodyBottomPadding, 0), child);
      },
    );
  }
}

class _BodyBottomPadding extends StatelessWidget {
  const _BodyBottomPadding();

  @override
  Widget build(BuildContext context) {
    final parent = context.findAncestorStateOfType<_DsScaffoldState>()!;
    final bottom = parent.widget.bodyPadding.onlyBottom();
    return ValueListenableBuilder(
      valueListenable: parent._bodyBottomPadding,
      builder: (context, height, child) {
        return SizedBox(
          width: double.infinity,
          height: height ?? bottom.toPadding(context).bottom,
        );
      },
    );
  }
}

class DsScaffoldBodyPadding extends AdaptivePadding {
  const DsScaffoldBodyPadding({
    super.padding = kPadding,
    super.paddingType = kPaddingType,
    super.bottomPaddingWhenHasDevicePadding =
        kBottomPaddingWhenHasDevicePadding,
  });

  static const zero = DsScaffoldBodyPadding(
    padding: EdgeInsets.zero,
    paddingType: .onlyInnerPadding,
    bottomPaddingWhenHasDevicePadding: 0,
  );

  static const kPadding = EdgeInsets.all(16);
  static const kPaddingType = AdaptivePaddingPaddingType.viewInsets;
  static const kBottomPaddingWhenHasDevicePadding = 6.0;
}

class DsScaffoldBottomWidgetPadding extends AdaptivePadding {
  const DsScaffoldBottomWidgetPadding({
    super.padding = kPadding,
    super.paddingType = kPaddingType,
    super.bottomPaddingWhenHasDevicePadding =
        kBottomPaddingWhenHasDevicePadding,
  });

  static const kPadding = EdgeInsets.only(
    top: 8,
    bottom: 16,
    left: 16,
    right: 16,
  );

  static const kPaddingType = DsScaffoldBodyPadding.kPaddingType;

  static const kBottomPaddingWhenHasDevicePadding =
      DsScaffoldBodyPadding.kBottomPaddingWhenHasDevicePadding;

  static const zero = DsScaffoldBottomWidgetPadding(
    padding: EdgeInsets.zero,
    paddingType: .onlyInnerPadding,
    bottomPaddingWhenHasDevicePadding: 0,
  );
}

extension on AdaptivePadding {
  double _bottom(BuildContext context) =>
      onlyBottom().toPadding(context, paddingType: .onlyInnerPadding).bottom;
  double _top(BuildContext context) => onlyTop().toPadding(context).top;
}

class LoadingListener<T extends Listenable>(
  final List<T> listenables,
  final bool Function(T) checkLoading, {
  final bool? ignoreTap,
  final DsScaffoldLoadingType? loadingType,
  final DsButtonType? bottomButtonTypeWhenLoading,
}) extends Listenable {
  //
  static LoadingListener<ValueNotifier<bool>> value(
    ValueNotifier<bool> value, {
    bool? ignoreTap,
    DsScaffoldLoadingType? loadingType,
    DsButtonType? bottomButtonTypeWhenLoading,
  }) {
    return LoadingListener<ValueNotifier<bool>>(
      [value],
      (t) => t.value,
      ignoreTap: ignoreTap,
      loadingType: loadingType,
      bottomButtonTypeWhenLoading: bottomButtonTypeWhenLoading,
    );
  }

  bool get isLoading => listenables.any(checkLoading);

  @override
  void addListener(VoidCallback listener) {
    Listenable.merge(listenables).addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    Listenable.merge(listenables).removeListener(listener);
  }
}

class const _LoadingBuilder({required final Widget child})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.findAncestorStateOfType<_DsScaffoldState>()!;
    return ListenableBuilder(
      listenable: Listenable.merge([?p.widget.loading]),
      child: child,
      builder: (context, child) {
        final theme = _theme(context, p.widget.loading);
        return IgnorePointer(
          ignoring: theme.ignoreTap,
          child: DsLoading.overlay(
            backgroundColor: theme.loadingType == .bodyReplace
                ? Color.fromARGB(0, 255, 255, 255)
                : null,
            show:
                (theme.loadingType == .bodyReplace ||
                    theme.loadingType == .bodyOverlay) &&
                theme.isLoading,
            child: Visibility.maintain(
              visible: theme.loadingType != .bodyReplace || !theme.isLoading,
              child: child!,
            ),
          ),
        );
      },
    );
  }

  ({
    bool isLoading,
    bool ignoreTap,
    DsScaffoldLoadingType loadingType,
  })
  _theme(BuildContext context, LoadingListener? loading) {
    final t = DsTheme.of(context).components.scaffold;
    if (loading == null || !loading.isLoading) {
      return (
        isLoading: false,
        ignoreTap: false,
        loadingType: .none,
      );
    }
    return (
      isLoading: true,
      ignoreTap: loading.ignoreTap ?? t.ignoreTap,
      loadingType: loading.loadingType ?? t.loadingType,
    );
  }
}

@DsThemePreview(group: 'DsScaffold', minWidth: 400)
Widget dsScaffoldPreview() {
  return Builder(
    builder: (context) {
      return Container(
        height: 800,
        decoration: BoxDecoration(
          border: .all(color: Color.fromARGB(255, 255, 255, 255)),
        ),
        child: DsScaffold(
          loading: .value(ValueNotifier(true), loadingType: .bottomWidget),
          appBar: DsAppBar(
            title: 'Title',
            backgroundColor: Color.fromARGB(255, 149, 149, 149),
          ),
          body: [
            Expanded(
              child: Container(
                // color: Color.fromARGB(255, 216, 216, 216),
                child: Column(
                  mainAxisAlignment: .center,
                  children: [
                    DsButton.filled(
                      text: 'Body',
                      // state: .loading,
                    ),
                  ],
                ),
              ),
            ),
          ],
          bottomWidget: .standard(
            primaryText: 'Primary Button',
            secondaryText: 'Secondary Button',
          ),
        ),
      );
    },
  );
}
