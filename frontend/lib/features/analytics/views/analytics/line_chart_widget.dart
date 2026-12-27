import 'package:flutter/material.dart';

import 'package:fl_chart/fl_chart.dart';

const double _widthPerWord = 80;
const double _chartHeight = 300;
const double _chartRightPadding = 40;
const double _frequencyHeadroom = 2;
const double _leftTitlesWidth = 30;
const double _wordLabelFontSize = 16;
const double _lineWidth = 3;

class LineChartWidget extends StatelessWidget {
  const LineChartWidget({super.key, required this.commonWords});

  final Map<String, int> commonWords;

  @override
  Widget build(BuildContext context) {
    final wordsByFrequency = commonWords.entries.toList()
      ..sort((first, second) => second.value.compareTo(first.value));

    final spots = [
      for (var position = 0; position < wordsByFrequency.length; position++)
        FlSpot(
          position.toDouble(),
          wordsByFrequency[position].value.toDouble(),
        ),
    ];

    final highestFrequency = wordsByFrequency.first.value.toDouble();
    final chartWidth = wordsByFrequency.length * _widthPerWord;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: chartWidth,
          height: _chartHeight,
          child: Padding(
            padding: const EdgeInsets.only(right: _chartRightPadding),
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: spots.length - 1,
                minY: 0,
                maxY: highestFrequency + _frequencyHeadroom,
                gridData: const FlGridData(show: true),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: _leftTitlesWidth,
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (position, titleMeta) =>
                          _buildWordLabel(context, wordsByFrequency, position),
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: Theme.of(context).colorScheme.primary,
                    barWidth: _lineWidth,
                    dotData: const FlDotData(show: true),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWordLabel(
    BuildContext context,
    List<MapEntry<String, int>> wordsByFrequency,
    double position,
  ) {
    final wordIndex = position.toInt();
    if (wordIndex < 0 || wordIndex >= wordsByFrequency.length) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 1),
      child: Text(
        wordsByFrequency[wordIndex].key,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: _wordLabelFontSize,
        ),
      ),
    );
  }
}
