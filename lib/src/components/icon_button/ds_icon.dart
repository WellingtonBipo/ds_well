import 'package:flutter/widgets.dart';

class DsIcon extends StatelessWidget {
  const DsIcon(
    IconData this.data, {
    this.color,
    this.size,
    super.key,
    this.applyTextScaling,
  });

  const DsIcon.asset(
    String this.data, {
    this.color,
    this.size,
    super.key,
    this.applyTextScaling,
  });

  final dynamic data;
  final Color? color;
  final double? size;
  final bool? applyTextScaling;

  DsIcon copyWith({
    dynamic data,
    (Color?,)? color,
    (double?,)? size,
  }) {
    return DsIcon(
      data ?? this.data,
      color: color == null ? this.color : color.$1,
      size: size == null ? this.size : size.$1,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (data is IconData) {
      return Icon(
        data,
        color: color,
        size: size,
        applyTextScaling: applyTextScaling,
      );
    }

    return Image.asset(
      data,
      color: color,
      width: size,
      height: size,
    );
  }
}
