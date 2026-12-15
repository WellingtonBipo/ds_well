import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:ds_well/src/components/icon_button/ds_icon_button.dart';
import 'package:ds_well/src/components/text/ds_text.dart';
import 'package:ds_well/src/components/text/ds_text_style.dart';
import 'package:ds_well/src/theme/ds_theme.dart';
import 'package:utils_well/utils_well.dart';

class const DsAppBar({
  final String? title,
  final DsTextStyle? titleStyle,
  final Color? itemsColor,
  final Color? backgroundColor,
  final void Function()? onBackTap,
  final List<Widget>? actions,
  super.key,
}) extends StatelessWidget {
  static const padding = 12.0;

  // static const kTitleTextStyle = DsTextStyle.title1;

  static double heightWithPadding(
    BuildContext context, {
    DsTextStyle? titleStyle,
  }) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final textScaler = MediaQuery.textScalerOf(context);
    final style = _titleTextStyle(context, titleStyle);
    return max(padding, topPadding) +
        max(
          DsIconButton.totalSize(context).height,
          (2 * textScaler.scale(style.fontSize)),
        ) +
        padding;
  }

  static DsTextStyle _titleTextStyle(
    BuildContext context,
    DsTextStyle? titleStyle,
  ) {
    final theme = DsTheme.of(context).components.scaffold;
    return titleStyle ?? theme.appBarTextStyle;
  }

  Color _titleColor(BuildContext context) =>
      itemsColor ?? DsTheme.of(context).components.scaffold.appBarTextColor;

  @override
  Widget build(BuildContext context) {
    final theme = DsTheme.of(context);
    final topPadding = MediaQuery.paddingOf(context).top;
    final titleTextStyle = _titleTextStyle(context, titleStyle);
    return Container(
      color: backgroundColor ?? theme.components.scaffold.appBarBackground,
      width: double.infinity,
      height: heightWithPadding(context, titleStyle: titleStyle),
      child: Column(
        children: [
          Spacer(flex: (topPadding + padding).toInt()),
          Stack(
            alignment: .centerRight,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: padding * 3),
                child: DsText(
                  title ?? '',
                  maxLines: 2,
                  textAlign: .center,
                  style: titleStyle ?? titleTextStyle,
                  color: _titleColor(context),
                ),
              ),
              _CloseButton(onBackTap),
              _Actions(),
            ],
          ),
          Spacer(flex: padding.toInt()),
        ],
      ),
    );
  }
}

class const _CloseButton(final void Function()? onBackTap)
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.findAncestorWidgetOfExactType<DsAppBar>()!;
    final theme = DsTheme.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    if (onBackTap == null &&
        (!Navigator.canPop(context) ||
            !(ModalRoute.of(context)?.isCurrent ?? false))) {
      return const SizedBox.shrink();
    }
    return Positioned(
      left: -0.5 * DsAppBar.padding,
      child: DsIconButton(
        icon: CupertinoIcons.chevron_left,
        color: p.itemsColor ?? theme.components.scaffold.appBarTextColor,
        size:
            textScaler.scale(.85) *
            DsAppBar._titleTextStyle(context, p.titleStyle).fontSize,
        onTap:
            onBackTap ??
            (() => Navigator.canPop(context) ? Navigator.pop(context) : null),
      ),
    );
  }
}

class const _Actions() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.findAncestorWidgetOfExactType<DsAppBar>()!;
    final actions = p.actions;
    if (actions == null || actions.isEmpty) return const SizedBox.shrink();
    final theme = DsTheme.of(context);
    final color = p.itemsColor ?? theme.components.scaffold.appBarTextColor;
    return DsThemeWidget(
      theme: DsTheme(
        components: DsThemeComponents(
          iconButton: DsIconButtonTheme(color: color),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: actions,
      ),
    );
  }
}

@DsThemePreview(group: 'DsAppBar')
Widget dsAppBarPreview() {
  return Builder(
    builder: (context) {
      final theme = DsTheme.of(context);
      return Column(
        spacing: 15,
        children:
            [
              DsAppBar(),
              DsAppBar(title: 'Title'),
              DsAppBar(
                title: 'Title body',
                titleStyle: .body,
              ),
              DsAppBar(
                title: 'onBackTap',
                onBackTap: () {},
              ),
              DsAppBar(
                title: 'Colored',
                onBackTap: () {},
                backgroundColor: const Color.fromARGB(255, 194, 194, 194),
                itemsColor: const Color.fromARGB(255, 54, 98, 244),
                actions: [
                  DsIconButton(
                    icon: CupertinoIcons.add,
                    color: const Color.fromARGB(255, 255, 235, 59),
                    onTap: () {},
                  ),
                  DsIconButton(
                    icon: CupertinoIcons.app,
                    onTap: () {},
                  ),
                ],
              ),
            ].mapToList(
              (e, i) => Container(
                decoration: BoxDecoration(
                  border: .all(
                    color: theme.components.scaffold.appBarTextColor,
                  ),
                ),
                child: e,
              ),
            ),
      );
    },
  );
}
