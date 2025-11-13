import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('אנליטיקס'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildChartCard(
              context,
              title: 'הרשמות בחודש האחרון',
              chart: LineChart(_buildLineChartData(theme)),
            ),
            const SizedBox(height: 24),
            _buildChartCard(
              context,
              title: 'מקורות תנועה',
              chart: BarChart(_buildBarChartData(theme)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard(BuildContext context, {required String title, required Widget chart}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: chart,
            ),
          ],
        ),
      ),
    );
  }

  LineChartData _buildLineChartData(ThemeData theme) {
    return LineChartData(
      gridData: const FlGridData(show: false),
      titlesData: const FlTitlesData(show: false),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: const [
            FlSpot(0, 1), FlSpot(1, 1.5), FlSpot(2, 1.4),
            FlSpot(3, 3.4), FlSpot(4, 2), FlSpot(5, 2.2), FlSpot(6, 1.8),
          ],
          isCurved: true,
          gradient: LinearGradient(
            colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
          ),
          barWidth: 5,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.primary.withOpacity(0.3),
                theme.colorScheme.secondary.withOpacity(0.1),
              ],
            ),
          ),
        ),
      ],
    );
  }

  BarChartData _buildBarChartData(ThemeData theme) {
    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      barGroups: [
        _makeGroupData(0, 8, theme),
        _makeGroupData(1, 10, theme),
        _makeGroupData(2, 14, theme),
        _makeGroupData(3, 15, theme),
        _makeGroupData(4, 13, theme),
        _makeGroupData(5, 10, theme),
      ],
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (double value, TitleMeta meta) {
              final style = TextStyle(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
                fontWeight: FontWeight.bold,
                fontSize: 14,
              );
              String text;
              switch (value.toInt()) {
                case 0: text = 'אתר'; break;
                case 1: text = 'פייסבוק'; break;
                case 2: text = 'אינסטגרם'; break;
                case 3: text = 'גוגל'; break;
                case 4: text = 'אחר'; break;
                default: text = ''; break;
              }
              return SideTitleWidget(axisSide: meta.axisSide, space: 8.0, child: Text(text, style: style));
            },
            reservedSize: 38,
          ),
        ),
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      gridData: const FlGridData(show: false),
    );
  }

  BarChartGroupData _makeGroupData(int x, double y, ThemeData theme) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          gradient: LinearGradient(
            colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
          width: 22,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }
}
