import 'package:flutter/material.dart';

/// A rounded outline for filled fields. Unlike [OutlineInputBorder], the label sits inside the fill
/// instead of across the top edge.
class FieldBorder extends OutlineInputBorder {
  const FieldBorder({super.borderSide, super.borderRadius});

  @override
  bool get isOutline => false;

  @override
  FieldBorder copyWith({BorderSide? borderSide, BorderRadius? borderRadius, double? gapPadding}) =>
      FieldBorder(borderSide: borderSide ?? this.borderSide, borderRadius: borderRadius ?? this.borderRadius);

  @override
  FieldBorder scale(double t) => FieldBorder(borderSide: borderSide.scale(t), borderRadius: borderRadius * t);

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is FieldBorder ? _mix(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is FieldBorder ? _mix(this, b, t) : super.lerpTo(b, t);

  static FieldBorder _mix(FieldBorder a, FieldBorder b, double t) => FieldBorder(
    borderSide: BorderSide.lerp(a.borderSide, b.borderSide, t),
    borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t)!,
  );

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) => super.paint(canvas, rect, textDirection: textDirection);
}
