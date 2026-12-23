import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/axis_scale.dart';
import '../../../core/utils/money.dart';

class ChartPoint {
  const ChartPoint(this.label, this.value, {required this.fullLabel});

  /// Under the bar.
  final String label;

  /// In the tooltip and for screen readers.
  final String fullLabel;

  /// Cents.
  final int value;
}

/// Sales per day, week or month. One series, so no legend; tap a bar for its exact amount.
class SalesChart extends StatelessWidget {
  const SalesChart({super.key, required this.points, this.height = 200});
  final List<ChartPoint> points;
  final double height;

  @override
  Widget build(BuildContext context) {
    final maxValue = points.fold<int>(0, (m, p) => math.max(m, p.value)) / 100;
    final axis = axisScale(maxValue);
    final style = AppText.caption.copyWith(fontSize: 12, fontFeatures: const [FontFeature.tabularFigures()]);
    // Axis text may grow with the phone's setting, but not so far that it covers the bars.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final factor = scaler.scale(12) / 12;
    final labelEvery = (points.length * factor / 7).ceil().clamp(1, 99);

    return Semantics(
      label: 'Sales chart. ${points.map((p) => '${p.fullLabel}: ${Money.format(p.value)}').join(', ')}',
      excludeSemantics: true,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: scaler),
        child: SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (_, box) => BarChart(
              duration: Motion.of(context),
              BarChartData(
                minY: 0,
                maxY: axis.top,
                alignment: BarChartAlignment.spaceBetween,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: axis.step,
                  getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.line, strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 48 * factor,
                      interval: axis.step,
                      getTitlesWidget: (v, meta) => Align(
                        alignment: Alignment.centerLeft,
                        child: Text(Money.compact((v * 100).round()), maxLines: 1, style: style),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28 * factor,
                      getTitlesWidget: (v, meta) {
                        final i = v.toInt();
                        // Count back from the newest so it always has a label.
                        if (i < 0 || i >= points.length || (points.length - 1 - i) % labelEvery != 0) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(points[i].label, style: style),
                        );
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.text,
                    tooltipBorderRadius: Corner.tag,
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipItem: (group, _, _, _) => BarTooltipItem(
                      '${points[group.x].fullLabel}\n${Money.format(points[group.x].value)}',
                      style.copyWith(color: AppColors.onAccent),
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < points.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: points[i].value / 100,
                          width: ((box.maxWidth - 48 * factor) / points.length * 0.5).clamp(4, 24),
                          color: AppColors.accent,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
