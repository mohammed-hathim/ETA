import 'package:intl/intl.dart';

class Helpers {
  /// Calculate power: P = V × I
  static double calculatePower(double voltage, double current) {
    return voltage * current;
  }

  /// Calculate energy increment in kWh
  /// power in Watts, intervalSeconds in seconds
  static double calculateEnergyIncrement(double power, int intervalSeconds) {
    // kWh = W × hours = W × (seconds / 3600)
    return (power * intervalSeconds) / 3600000.0;
  }

  /// Format number to specified decimal places
  static String formatNumber(double value, {int decimals = 2}) {
    return value.toStringAsFixed(decimals);
  }

  /// Format power with appropriate unit
  static String formatPower(double watts) {
    if (watts >= 1000) {
      return '${(watts / 1000).toStringAsFixed(2)} kW';
    }
    return '${watts.toStringAsFixed(1)} W';
  }

  /// Format energy with appropriate unit
  static String formatEnergy(double kwh) {
    if (kwh >= 1000) {
      return '${(kwh / 1000).toStringAsFixed(2)} MWh';
    }
    return '${kwh.toStringAsFixed(3)} kWh';
  }

  /// Format time for graph labels
  static String formatTime(DateTime time) {
    return DateFormat('HH:mm:ss').format(time);
  }

  /// Format time short
  static String formatTimeShort(DateTime time) {
    return DateFormat('HH:mm').format(time);
  }

  /// Get power level description
  static String getPowerLevel(double watts) {
    if (watts < 500) return 'Low';
    if (watts < 2000) return 'Moderate';
    if (watts < 4000) return 'High';
    return 'Very High';
  }

  /// Get color-coded percentage (0.0 - 1.0)
  static double getPowerPercentage(double watts, double maxWatts) {
    return (watts / maxWatts).clamp(0.0, 1.0);
  }
}
