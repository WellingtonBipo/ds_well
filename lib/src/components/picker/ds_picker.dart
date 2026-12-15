import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPicker;
import 'package:flutter/widgets.dart';

import 'package:ds_well/src/components/text/ds_text.dart';
import 'package:ds_well/src/components/text/ds_text_style.dart';
import 'package:ds_well/src/theme/ds_theme.dart';

class const DsPicker<T>({
  required final Iterable<T> items,
  required final bool looping,
  required final void Function(T item, int index) onChange,
  final FixedExtentScrollController? _controller,
  final void Function(T item, int index)? onTapItem,
  final String Function(T item)? textParser,
  final bool onTapItemMoveToItem = true,
  final int initialValueIdx = 0,
  super.key,
}) extends StatefulWidget {
  //
  static const padding = 5.0;

  static DsTextStyle textStyle(BuildContext context) {
    return DsTheme.of(context).components.picker.style;
  }

  @override
  State<DsPicker<T>> createState() => _DsPickerState<T>();
}

class _DsPickerState<T> extends State<DsPicker<T>> {
  late final _controller =
      widget._controller ??
      _FixedExtentScrollController(widget.items, widget.initialValueIdx);

  @override
  void dispose() {
    if (_controller is _FixedExtentScrollController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textHeight = DsPicker.textStyle(
      context,
    ).textWidgetSize(context).height;
    final itemExtent = textHeight + (2 * DsPicker.padding);
    return CupertinoPicker(
      looping: widget.looping,
      squeeze: 1.4,
      diameterRatio: 1.2,
      backgroundColor: Color(0x00000000),
      itemExtent: itemExtent,
      scrollController: _controller,
      onSelectedItemChanged: (e) =>
          widget.onChange(widget.items.elementAt(e), e),
      children: [
        for (var i = 0; i < widget.items.length; i++)
          _Item<T>(i, itemExtent, this),
      ],
    );
  }
}

class const _Item<T>(
  final int i,
  final double itemExtent,
  final _DsPickerState<T> state,
) extends StatelessWidget {
  //
  @override
  Widget build(BuildContext context) {
    final item = state.widget.items.elementAt(i);
    final text = state.widget.textParser?.call(item) ?? item.toString();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        state.widget.onTapItem?.call(item, i);
        if (!state.widget.onTapItemMoveToItem) return;
        state._controller._animateToCloserItem(i);
      },
      child: Container(
        height: itemExtent,
        width: double.infinity,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(DsPicker.padding),
        child: DsText(text, style: DsPicker.textStyle(context)),
      ),
    );
  }
}

class _FixedExtentScrollController extends FixedExtentScrollController {
  _FixedExtentScrollController(Iterable items, int initialValueIdx)
    : super(
        initialItem: initialValueIdx >= items.length
            ? items.length - 1
            : initialValueIdx < 0
            ? 0
            : initialValueIdx,
      );
}

extension on FixedExtentScrollController {
  void _animateToCloserItem(int item) {
    animateToItem(
      item,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }
}

@DsThemePreview(group: 'DsPicker')
Widget dsPickerPreview() {
  return SizedBox(
    height: 80,
    child: DsPicker(
      looping: true,
      initialValueIdx: 2,
      items: List.generate(20, (i) => i),
      onChange: (item, index) {},
      textParser: (item) => 'Item ${item + 1}',
      onTapItem: (item, index) =>
          debugPrint('Tapped item: $item at index: $index'),
    ),
  );
}
