import 'package:ds_well/src/components/scaffold/ds_scaffold.dart';
import 'package:ds_well/src/components/text/ds_text.dart';
import 'package:ds_well/src/components/text/ds_text_style.dart';
import 'package:ds_well/src/theme/ds_theme.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:flutter/widgets.dart';

export 'package:ds_well/src/theme/components/ds_button_theme.dart';

class DsButton extends StatefulWidget {
  const new({
    required this.text,
    required this.type,
    this.onTap,
    this.padding,
    this.leading,
    this.state,
    this.isDanger,
    this.expand = true,
    super.key,
  });

  const new text({
    required this.text,
    this.onTap,
    this.padding,
    this.state,
    this.isDanger,
    this.expand = true,
    super.key,
  }) : type = .text,
       leading = null;

  const new filled({
    required this.text,
    this.onTap,
    this.padding,
    this.leading,
    this.state,
    this.isDanger,
    this.expand = true,
    super.key,
  }) : type = .filled;

  const new outlined({
    required this.text,
    this.onTap,
    this.padding,
    this.leading,
    this.state,
    this.isDanger,
    this.expand = true,
    super.key,
  }) : type = .outlined;

  final String text;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final DsButtonType type;
  final bool expand;
  final Widget? leading;
  final DsButtonState? state;
  final bool? isDanger;

  static DsButtonDecoration kDecoration(
    BuildContext context,
    DsButtonType type,
    DsButtonState state,
    bool? isDanger,
  ) {
    final danger = isDanger ?? false;
    final theme = DsTheme.of(context).components.button;
    Color textColor, backgroundColor, borderColor;
    var loadingColor = theme.loading;

    switch (type) {
      case .text:
        textColor = danger ? theme.textDanger : theme.text;
        if (danger) loadingColor = textColor;
        if (state == .disabled) {
          textColor = danger ? theme.textDangerDisabled : theme.textDisabled;
        }
        backgroundColor = Color.fromARGB(0, 0, 0, 0);
        borderColor = backgroundColor;
      case .filled:
        textColor = theme.filledText;
        loadingColor = textColor;
        backgroundColor = danger ? theme.filledDanger : theme.filled;
        if (state == .disabled) {
          backgroundColor = danger
              ? theme.filledDangerDisabled
              : theme.filledDisabled;
        }
        borderColor = backgroundColor;
      case .outlined:
        textColor = danger ? theme.outlinedDanger : theme.outlined;
        if (danger) loadingColor = textColor;
        if (state == .disabled) {
          textColor = danger
              ? theme.outlinedDangerDisabled
              : theme.outlinedDisabled;
        }
        backgroundColor = Color.fromARGB(0, 0, 0, 0);
        borderColor = textColor;
    }

    return DsButtonDecoration(
      textColor: textColor,
      loadingColor: loadingColor,
      boxDecoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(width: 1, color: borderColor),
      ),
    );
  }

  static const kPadding = EdgeInsets.symmetric(vertical: 12, horizontal: 10);

  @override
  State<DsButton> createState() => _DsButtonState();
}

class _DsButtonState extends State<DsButton>
    with SingleTickerProviderStateMixin {
  late final _onTapEffectController = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 100),
    reverseDuration: Duration(milliseconds: 100),
  );

  LoadingListener? _scaffoldLoadingListener;

  Animation<Color?> get _onTapEffect => _onTapEffectController.drive(
    ColorTween(
      begin: Color.fromARGB(0, 213, 213, 213),
      end: Color.fromARGB(90, 213, 213, 213),
    ),
  );

  @override
  void initState() {
    super.initState();
    _initLoadingListener();
  }

  @override
  void didUpdateWidget(covariant DsButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scaffoldLoadingListener?.removeListener(_listenLoading);
    _initLoadingListener();
  }

  @override
  void dispose() {
    _onTapEffectController.dispose();
    _scaffoldLoadingListener?.removeListener(_listenLoading);
    super.dispose();
  }

  void _initLoadingListener() {
    _scaffoldLoadingListener = DsScaffoldBottomWidget.loadingListenerOf(
      context,
    );
    _scaffoldLoadingListener?.addListener(_listenLoading);
  }

  void _listenLoading() => setState(() {});

  bool get isEnabled =>
      widget.state == .enabled || (widget.state == null && !isLoading);

  bool get isLoading {
    if (widget.state != null) return widget.state == .loading;
    return (_scaffoldLoadingListener?.loadingType == .bottomWidget &&
        (_scaffoldLoadingListener?.isLoading ?? false) &&
        widget.type ==
            DsTheme.of(context)
                .components
                .scaffold
                .bottomButtonTypeWhenLoading);
  }

  @override
  Widget build(BuildContext context) {
    final decoration = DsButton.kDecoration(
      context,
      widget.type,
      widget.state ?? .enabled,
      widget.isDanger,
    );
    final textSize = DsTextStyle.body.textWidgetSize(context);
    final textHeight = textSize.height;
    return GestureDetector(
      behavior: .opaque,
      onTapDown: (_) {
        if (!isEnabled) return;
        _onTapEffectController.forward();
      },
      onTapCancel: () {
        if (!isEnabled) return;
        _onTapEffectController.reverse();
      },
      onTapUp: (_) async {
        if (!isEnabled) return;
        widget.onTap?.call();
        if (_onTapEffectController.status == .forward) {
          await _onTapEffectController.forward();
        }
        return _onTapEffectController.reverse();
      },
      child: Stack(
        children: [
          Container(
            alignment: widget.expand ? .center : null,
            width: widget.expand ? double.infinity : null,
            padding: widget.padding ?? DsButton.kPadding,
            decoration: decoration.boxDecoration,
            child: Row(
              mainAxisSize: widget.expand ? .max : .min,
              mainAxisAlignment: .center,
              children: [
                if (widget.leading != null) ...[
                  SizedBox.square(dimension: textHeight, child: widget.leading),
                  const SizedBox(width: 10),
                ],
                _Content(widget, decoration, textHeight),
              ],
            ),
          ),
          ValueListenableBuilder(
            valueListenable: _onTapEffect,
            builder: (context, color, child) => Positioned.fill(
              child: DecoratedBox(
                decoration: decoration.boxDecoration.copyWith(
                  color: color,
                  border: .all(color: Color(0x00000000)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content(this.widget, this.decoration, this.textHeight);

  final DsButton widget;
  final DsButtonDecoration decoration;
  final double textHeight;

  @override
  Widget build(BuildContext context) {
    final parent = context.findAncestorStateOfType<_DsButtonState>()!;
    final child = !parent.isLoading
        ? DsText(
            widget.text,
            color: decoration.textColor,
            style: .body,
          )
        : SizedBox.square(
            dimension: textHeight * 1.16,
            child: CircularProgressIndicator(
              strokeWidth: 1.75,
              color: decoration.loadingColor,
            ),
          );
    return Flexible(child: child);
  }
}

enum DsButtonType { text, filled, outlined }

extension DsButtonTypeExt on DsButtonType? {
  bool get isText => this == .text;
  bool get isFilled => this == .filled;
  bool get isOutlined => this == .outlined;
}

enum DsButtonState { enabled, disabled, loading }

class DsButtonDecoration {
  DsButtonDecoration({
    required this.textColor,
    required this.loadingColor,
    required this.boxDecoration,
  });

  final Color textColor;
  final Color loadingColor;
  final BoxDecoration boxDecoration;
}

@DsThemePreview(group: 'DsButton', name: 'Text')
Widget dsButtonPreview() => _Group(.text);

@DsThemePreview(group: 'DsButton', name: 'Outlined')
Widget dsButtonPreview2() => _Group(.outlined);

@DsThemePreview(group: 'DsButton', name: 'Filled')
Widget dsButtonPreview3() => _Group(.filled);

class _Group extends StatelessWidget {
  const _Group(this.type);

  final DsButtonType type;

  @override
  Widget build(BuildContext context) {
    Widget row(String name, bool isDanger) => Row(
      spacing: 10,
      mainAxisSize: MainAxisSize.max,
      children: [
        Expanded(
          child: DsButton(
            type: type,
            text: 'Enabled',
            isDanger: isDanger,
          ),
        ),
        Expanded(
          child: DsButton(
            type: type,
            text: '',
            state: .loading,
            isDanger: isDanger,
          ),
        ),
        Expanded(
          child: DsButton(
            type: type,
            text: 'Disabled',
            state: .disabled,
            isDanger: isDanger,
          ),
        ),
      ],
    );

    return Column(
      spacing: 10,
      children: [
        row('Normal', false),
        row('Danger', true),
      ],
    );
  }
}
