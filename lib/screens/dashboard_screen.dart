import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:eta/providers/energy_provider.dart';
import 'package:eta/utils/constants.dart';
import 'package:eta/utils/helpers.dart';
import 'package:eta/widgets/gauge_widget.dart';
import 'package:eta/widgets/stat_card.dart';
import 'package:eta/widgets/status_indicator.dart';
import 'package:eta/widgets/device_toggle.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EnergyProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return _buildLoadingState(context);
        }

        if (provider.error != null && !provider.isConnected) {
          return _buildErrorState(context, provider);
        }

        return _buildDashboard(context, provider);
      },
    );
  }

  Widget _buildDashboard(BuildContext context, EnergyProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final data = provider.sensorData;
    final isAlert = provider.isLimitExceeded;

    return RefreshIndicator(
      onRefresh: () async => provider.initialize(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        child: Column(
          children: [
            // Connection & Device Status Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusIndicator(isOnline: data.isDeviceOn, label: 'Device'),
                StatusIndicator(
                    isOnline: provider.isConnected, label: 'Firebase'),
              ],
            ),
            const SizedBox(height: 20),

            // Alert Banner
            if (isAlert) _buildAlertBanner(context, provider),
            if (isAlert) const SizedBox(height: 16),

            // Power Gauge
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                border: Border.all(
                  color: isAlert
                      ? AppColors.danger.withAlpha(100)
                      : (isDark
                          ? AppColors.darkCardBorder
                          : Colors.grey.withAlpha(30)),
                  width: isAlert ? 1.5 : 1,
                ),
                boxShadow: isAlert
                    ? [
                        BoxShadow(
                          color: AppColors.danger.withAlpha(20),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ]
                    : null,
              ),
              child: Column(
                children: [
                  Text(
                    'POWER USAGE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white38 : Colors.black38,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: GaugeWidget(
                      value: data.power,
                      maxValue: AppConstants.maxPower,
                      label: Helpers.getPowerLevel(data.power),
                      unit: 'Watts',
                      isAlert: isAlert,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Stats Grid
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.35,
              children: [
                StatCard(
                  icon: Icons.bolt_rounded,
                  label: 'CURRENT',
                  value: Helpers.formatNumber(data.current),
                  unit: 'A',
                  isAlert: isAlert,
                  accentColor: AppColors.warning,
                ),
                StatCard(
                  icon: Icons.electrical_services_rounded,
                  label: 'VOLTAGE',
                  value: Helpers.formatNumber(data.voltage, decimals: 0),
                  unit: 'V',
                  isAlert: isAlert,
                  accentColor: AppColors.info,
                ),
                StatCard(
                  icon: Icons.flash_on_rounded,
                  label: 'POWER',
                  value: Helpers.formatNumber(data.power, decimals: 1),
                  unit: 'W',
                  isAlert: isAlert,
                  accentColor: AppColors.primaryStart,
                ),
                StatCard(
                  icon: Icons.battery_charging_full_rounded,
                  label: 'ENERGY',
                  value: Helpers.formatNumber(data.energy, decimals: 3),
                  unit: 'kWh',
                  isAlert: isAlert,
                  accentColor: AppColors.success,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Energy Limit Progress
            _buildLimitProgress(context, provider),
            const SizedBox(height: 16),

            // Device Toggle
            DeviceToggle(
              isOn: provider.deviceToggle,
              onChanged: (value) => provider.toggleDevice(value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertBanner(BuildContext context, EnergyProvider provider) {
    return AnimatedContainer(
      duration: AppConstants.fastAnimDuration,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            AppColors.danger.withAlpha(30),
            AppColors.danger.withAlpha(15),
          ],
        ),
        border: Border.all(
          color: AppColors.danger.withAlpha(80),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppColors.danger.withAlpha(40),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.danger,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Energy Limit Exceeded!',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.danger,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${Helpers.formatNumber(provider.sensorData.energy, decimals: 3)} / ${Helpers.formatNumber(provider.energyLimit, decimals: 3)} kWh',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.danger.withAlpha(180),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLimitProgress(BuildContext context, EnergyProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final percentage = provider.limitPercentage;
    final isAlert = provider.isLimitExceeded;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : Colors.grey.withAlpha(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Energy Limit',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              Text(
                '${Helpers.formatNumber(provider.sensorData.energy, decimals: 3)} / ${Helpers.formatNumber(provider.energyLimit, decimals: 1)} kWh',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isAlert
                      ? AppColors.danger
                      : (isDark ? Colors.white54 : Colors.black45),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percentage.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor:
                  isDark ? Colors.white.withAlpha(15) : Colors.black.withAlpha(10),
              valueColor: AlwaysStoppedAnimation<Color>(
                isAlert
                    ? AppColors.danger
                    : (percentage > 0.7
                        ? AppColors.warning
                        : AppColors.success),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Shimmer.fromColors(
        baseColor: isDark ? Colors.white10 : Colors.grey.shade300,
        highlightColor: isDark ? Colors.white24 : Colors.grey.shade100,
        child: Column(
          children: [
            // Gauge placeholder
            Container(
              width: double.infinity,
              height: 280,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            // Cards placeholder
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.35,
              children: List.generate(
                4,
                (index) => Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, EnergyProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 64,
              color: isDark ? Colors.white24 : Colors.black26,
            ),
            const SizedBox(height: 20),
            Text(
              'Connection Error',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.error ?? 'Unable to connect to Firebase',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white54 : Colors.black45,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => provider.initialize(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryStart,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
