import 'package:flutter/material.dart';

import 'package:fl_chart/fl_chart.dart';

const double _chartHeight = 320;
const double _chartPadding = 32;
const int _tickCount = 5;
const double _titleFontSize = 14;
const double _pointRadius = 4;
const int _fillAlpha = 90;

class RadarChartWidget extends StatelessWidget {
  const RadarChartWidget({
    super.key,
    required this.categories,
    required this.categoryValues,
  });

  final List<String> categories;
  final List<double> categoryValues;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final gridBorder = BorderSide(color: colorScheme.outlineVariant);

    return SizedBox(
      height: _chartHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(_chartPadding),
            child: RadarChart(
              RadarChartData(
                tickBorderData: gridBorder,
                ticksTextStyle: const TextStyle(color: Colors.transparent),
                tickCount: _tickCount,
                radarBorderData: gridBorder,
                gridBorderData: gridBorder,
                titleTextStyle: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: _titleFontSize,
                ),
                getTitle: (index, angle) =>
                    RadarChartTitle(text: categories[index]),
                dataSets: [
                  RadarDataSet(
                    fillColor: colorScheme.primary.withAlpha(_fillAlpha),
                    borderColor: colorScheme.primary,
                    entryRadius: _pointRadius,
                    dataEntries: categoryValues
                        .map(
                          (categoryValue) => RadarEntry(value: categoryValue),
                        )
                        .toList(),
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
