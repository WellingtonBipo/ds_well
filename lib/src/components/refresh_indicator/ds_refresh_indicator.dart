import 'dart:math';

import 'package:ds_well/src/components/text/ds_text.dart';
import 'package:ds_well/src/theme/ds_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:utils_well/utils_well.dart';

class const DsRefreshIndicator({
  required final Future<void> Function() onRefresh,
  required final Widget child,
  final double? scrollOffset,
  final double? startOffset,
  super.key,
}) extends StatefulWidget {
  @override
  State<DsRefreshIndicator> createState() => _DsRefreshIndicatorState();
}

class _DsRefreshIndicatorState extends State<DsRefreshIndicator> {
  //
  final _scrollNotification = ValueNotifier<ScrollNotification?>(null);

  @override
  void dispose() {
    _scrollNotification.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            _scrollNotification.value = notification;
            return true;
          },
          child: widget.child,
        ),
        _Indicator(),
      ],
    );
  }
}

class const _Indicator() extends StatefulWidget {
  @override
  State<_Indicator> createState() => _IndicatorState();
}

class _IndicatorState extends State<_Indicator>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );

  late _DsRefreshIndicatorState p;
  var _startOffset = 0.0;
  var _displacement = 0.0;

  final _tween = CurveTween(curve: Curves.easeInOut);
  final _isLoading = ValueNotifier(false);
  final _lastNots = <ScrollNotification>[];

  @override
  void initState() {
    super.initState();
    p = context.findAncestorStateOfType()!;
    p._scrollNotification.addListener(_onScrollNotification);
    _setInitValues();
  }

  @override
  void dispose() {
    _controller.dispose();
    p._scrollNotification.removeListener(_onScrollNotification);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _Indicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    _setInitValues();
  }

  void _setInitValues() {
    _startOffset = -_halfStrokeWidth + (p.widget.startOffset ?? 0);
    _displacement = (p.widget.scrollOffset ?? 80) - _startOffset;
  }

  void _onScrollNotification() {
    if (_controller.isAnimating) return;
    final notification = p._scrollNotification.value;
    if (notification == null || _isLoading.value) return _setLastNots();
    if (!_startDragOnEdge()) return _setLastNots();
    _setOffSet();
    if (_userIsDragging()) return _setLastNots();
    if (_userStopDraggingInsideOfScrollOffset()) return _setLastNots();
    _isLoading.value = true;
    p.widget.onRefresh().whenComplete(() {
      _controller.reverse().whenCompleteOrCancel(
        () => _isLoading.value = false,
      );
    });
    _setLastNots();
  }

  void _setLastNots() => p._scrollNotification.value?.let(
    (n) => _lastNots
      ..removeWhere((e) => e.runtimeType == n.runtimeType)
      ..add(n),
  );

  bool? _onTop() {
    final dir = p._scrollNotification.value?.metrics.axisDirection;
    return dir != .up && dir != .down ? null : dir == .down;
  }

  var _dragOnEdge = false;
  bool _startDragOnEdge() {
    switch (p._scrollNotification.value) {
      case final ScrollStartNotification not:
        if (_dragOnEdge = not.metrics.pixels == 0) break;
      case ScrollEndNotification():
        _dragOnEdge = false;
        _lastNots.clear();
        _controller.reverse();
      case final UserScrollNotification not:
        if (not.direction != .reverse || !_dragOnEdge) break;
        if (_lastNots.lastOrNull is ScrollStartNotification) {
          _dragOnEdge = false;
        }
    }
    return _dragOnEdge;
  }

  void _setOffSet() {
    final notification = p._scrollNotification.value;
    if (notification == null) return;
    var newOffset = notification.metrics.pixels;
    if (newOffset > 0) newOffset = 0;
    newOffset = newOffset.abs();
    newOffset = newOffset.clamp(0, _displacement) / _displacement;
    if (newOffset == _controller.value) return;
    _controller.value = newOffset;
  }

  bool _userIsDragging() {
    if (p._scrollNotification.value is ScrollStartNotification) return true;
    if (p._scrollNotification.value is UserScrollNotification) return true;
    return p._scrollNotification.value
            ?.letType<ScrollUpdateNotification>()
            ?.dragDetails !=
        null;
  }

  bool _userStopDraggingInsideOfScrollOffset() {
    final lastOffset = _lastNots.lastOrNull?.metrics.pixels.abs();
    if (lastOffset == null) return false;
    return lastOffset <= _displacement;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_controller, _isLoading]),
      builder: (context, _) {
        final onTop = _onTop();
        if (onTop == null) return const SizedBox.shrink();
        final v = _controller.value;
        final mqPadding = MediaQuery.paddingOf(context);
        if (v == 0) return const SizedBox.shrink();
        final offsetPos =
            (_userIsDragging() ? v : _tween.transform(v)) * _displacement;
        final movement = offsetPos * (onTop ? .5 : 1.5);
        var offset = min(_displacement, movement);
        offset += _startOffset;
        if (!onTop) offset -= _size;
        offset += (onTop ? mqPadding.top : mqPadding.bottom);
        return Positioned(
          left: 0,
          right: 0,
          top: onTop ? offset : null,
          bottom: onTop ? null : offset,
          child: Align(
            alignment: .center,
            child: SizedBox.square(
              dimension: _size,
              child: CircularProgressIndicator(
                strokeWidth: _strokeWidth,
                value: _isLoading.value ? null : offsetPos / _displacement,
                color: DsTheme.of(context).colors.brand1,
              ),
            ),
          ),
        );
      },
    );
  }
}

const _size = 38.0;
const _strokeWidth = 4.8;
const _halfStrokeWidth = _strokeWidth / 2;

@DsThemePreview(group: 'DsRefreshIndicator')
Widget dsRefreshIndicatorPreview() {
  return SizedBox(
    height: 500,
    child: RefreshIndicator(
      onRefresh: () => Future.delayed(const Duration(milliseconds: 1000)),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            for (var i = 0; i < 30; i++) DsText('Item $i', textAlign: .center),
          ],
        ),
      ),
    ),
  );
}
