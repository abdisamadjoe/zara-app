import 'dart:math' as math;

/// Round steps for a chart axis: 1, 2, 2.5 or 5 times a power of ten, with at most [maxTicks] lines above zero.
({double step, double top}) axisScale(double maxValue, {int maxTicks = 4}) {
  if (maxValue <= 0) return (step: 25, top: 100);
  final rough = maxValue / maxTicks;
  final power = math.pow(10, (math.log(rough) / math.ln10).floor()).toDouble();
  final step = [1.0, 2.0, 2.5, 5.0, 10.0].map((m) => m * power).firstWhere((s) => s >= rough - 1e-9);
  return (step: step, top: (maxValue / step - 1e-9).ceil() * step);
}
