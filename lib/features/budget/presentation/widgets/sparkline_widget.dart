import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Tiny inline sparkline chart for KPI cards and indicators.
class SparklineWidget extends StatelessWidget {
  const SparklineWidget({
    super.key,
    required this.values,
    this.color,
    this.width = 60,
    this.height = 20,
  });

  final List<double> values;
  final Color? color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) return SizedBox(width: width, height: height);

    final c = color ?? Colors.grey[400]!;
    final spots = <FlSpot>[
      for (var i = 0; i < values.length; i++)
        FlSpot(i.toDouble(), values[i]),
    ];

    return SizedBox(
      width: width,
      height: height,
      child: LineChart(LineChartData(
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: c,
            barWidth: 1.5,
            dotData: const FlDotData(show: false),
          ),
        ],
        titlesData: const FlTitlesData(show: false),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
      )),
    );
  }
}
