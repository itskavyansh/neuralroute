import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math';

class ImpactBarChart extends StatelessWidget {
  const ImpactBarChart({super.key});

  List<BarChartGroupData> _generateData() {
    final List<BarChartGroupData> bars = [];
    final random = Random(42); 

    for (int i = 1; i <= 30; i++) {
      double value;
      if (i <= 10) {
        value = 60.0 + random.nextInt(11); 
      } else {
        value = 70.0 + (((i - 10) / 20) * 24) + random.nextInt(5);
        if (value > 100) value = 100;
      }

      bars.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: value,
              color: i <= 10 ? const Color(0xFF445577) : Colors.green.shade600,
              width: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    }
    return bars;
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2.5,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceEvenly,
          maxY: 100,
          minY: 0,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (val, meta) {
                  return Text('${val.toInt()}%', style: const TextStyle(color: Colors.grey, fontSize: 10));
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, meta) {
                  if (val % 5 == 0 || val == 1) {
                    return Text('D$val', style: const TextStyle(color: Colors.grey, fontSize: 10));
                  }
                  return const SizedBox();
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (val) => FlLine(color: const Color(0xFF2A2A35), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          barGroups: _generateData(),
          extraLinesData: ExtraLinesData(
            verticalLines: [
              VerticalLine(
                x: 10,
                color: const Color(0xFF4a8fff),
                strokeWidth: 2,
                dashArray: [5, 5],
                label: VerticalLineLabel(
                  show: true,
                  alignment: Alignment.topRight,
                  padding: const EdgeInsets.only(left: 8, top: 4),
                  style: const TextStyle(color: Color(0xFF4a8fff), fontSize: 12, fontWeight: FontWeight.bold),
                  labelResolver: (line) => 'NeuralRoute Activated',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}