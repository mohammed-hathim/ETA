import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:eta/providers/energy_provider.dart';
import 'package:eta/utils/constants.dart';
import 'package:eta/utils/helpers.dart';

class GraphScreen extends StatelessWidget {
  const GraphScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EnergyProvider>(
      builder: (context, provider, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final history = provider.powerHistory;
        final isAlert = provider.isLimitExceeded;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                'Power Usage',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Real-time power consumption over time',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.white38 : Colors.black38,
                ),
              ),
              const SizedBox(height: 24),

              // Chart Card
              Container(
                width: double.infinity,
                height: 300,
                padding: const EdgeInsets.fromLTRB(12, 24, 20, 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: isDark ? AppColors.darkCard : AppColors.lightCard,
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkCardBorder
                        : Colors.grey.withAlpha(30),
                  ),
                ),
                child: history.isEmpty
                    ? _buildEmptyChart(isDark)
                    : _buildChart(context, provider, isDark, isAlert),
              ),
              const SizedBox(height: 20),

              // Stats Row
              _buildStatsRow(context, provider, isDark),
              const SizedBox(height: 20),

              // Live Reading Card
              _buildLiveReading(context, provider, isDark, isAlert),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChart(BuildContext context, EnergyProvider provider,
      bool isDark, bool isAlert) {
    final history = provider.powerHistory;

    // Build spots
    final spots = <FlSpot>[];
    for (int i = 0; i < history.length; i++) {
      spots.add(FlSpot(i.toDouble(), history[i].power));
    }

    final lineColor = isAlert ? AppColors.danger : AppColors.chartLine;

    // Calculate max Y
    double maxY = provider.maxPower * 1.2;
    if (maxY < 100) maxY = 100;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (spots.length - 1).toDouble().clamp(1, double.infinity),
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawHorizontalLine: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 4,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: isDark ? Colors.white.withAlpha(8) : Colors.black.withAlpha(8),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 50,
              interval: maxY / 4,
              getTitlesWidget: (value, meta) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    '${value.toInt()}W',
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark ? Colors.white24 : Colors.black26,
                    ),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: (spots.length / 5).clamp(1, double.infinity),
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx >= 0 && idx < history.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      Helpers.formatTimeShort(history[idx].time),
                      style: TextStyle(
                        fontSize: 9,
                        color: isDark ? Colors.white24 : Colors.black26,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: lineColor,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, bar, index) {
                if (index == spots.length - 1) {
                  return FlDotCirclePainter(
                    radius: 5,
                    color: lineColor,
                    strokeWidth: 2,
                    strokeColor: isDark ? AppColors.darkCard : Colors.white,
                  );
                }
                return FlDotCirclePainter(radius: 0, color: Colors.transparent);
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  lineColor.withAlpha(60),
                  lineColor.withAlpha(5),
                ],
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (spot) =>
                isDark ? AppColors.darkSurface : Colors.white,
            tooltipRoundedRadius: 12,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final idx = spot.x.toInt();
                final time = idx < history.length
                    ? Helpers.formatTime(history[idx].time)
                    : '';
                return LineTooltipItem(
                  '${spot.y.toStringAsFixed(1)} W\n$time',
                  TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Widget _buildEmptyChart(bool isDark) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.show_chart_rounded,
            size: 48,
            color: isDark ? Colors.white12 : Colors.black12,
          ),
          const SizedBox(height: 12),
          Text(
            'Waiting for data...',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white24 : Colors.black26,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Power readings will appear here',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white12 : Colors.black12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(
      BuildContext context, EnergyProvider provider, bool isDark) {
    return Row(
      children: [
        _buildStatItem('Min', '${Helpers.formatNumber(provider.minPower, decimals: 1)} W',
            AppColors.success, isDark),
        const SizedBox(width: 12),
        _buildStatItem('Avg', '${Helpers.formatNumber(provider.avgPower, decimals: 1)} W',
            AppColors.info, isDark),
        const SizedBox(width: 12),
        _buildStatItem('Max', '${Helpers.formatNumber(provider.maxPower, decimals: 1)} W',
            AppColors.warning, isDark),
      ],
    );
  }

  Widget _buildStatItem(
      String label, String value, Color color, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : Colors.grey.withAlpha(30),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveReading(BuildContext context, EnergyProvider provider,
      bool isDark, bool isAlert) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : Colors.grey.withAlpha(30),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: LinearGradient(
                colors: isAlert
                    ? [AppColors.danger, AppColors.danger.withAlpha(180)]
                    : [AppColors.primaryStart, AppColors.primaryEnd],
              ),
            ),
            child: const Icon(
              Icons.electric_meter_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Live Power Reading',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  Helpers.formatPower(provider.sensorData.power),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: isAlert
                        ? AppColors.danger
                        : AppColors.primaryStart,
                  ),
                ),
              ],
            ),
          ),
          // Animated live dot
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.5, end: 1.0),
            duration: const Duration(milliseconds: 1000),
            builder: (context, value, child) {
              return Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.success.withAlpha((255 * value).toInt()),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
