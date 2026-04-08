class SensorData {
  final double current;
  final double voltage;
  final double power;
  final double energy;
  final bool isDeviceOn;
  final DateTime timestamp;

  SensorData({
    required this.current,
    this.voltage = 230.0,
    double? power,
    this.energy = 0.0,
    this.isDeviceOn = false,
    DateTime? timestamp,
  })  : power = power ?? (voltage * current),
        timestamp = timestamp ?? DateTime.now();

  factory SensorData.fromFirebase(dynamic currentValue, double energy) {
    final double current =
        (currentValue is num) ? currentValue.toDouble() : 0.0;
    return SensorData(
      current: current,
      voltage: 230.0,
      energy: energy,
      isDeviceOn: current > 0.05,
    );
  }

  factory SensorData.empty() {
    return SensorData(
      current: 0.0,
      energy: 0.0,
      isDeviceOn: false,
    );
  }

  SensorData copyWith({
    double? current,
    double? voltage,
    double? power,
    double? energy,
    bool? isDeviceOn,
    DateTime? timestamp,
  }) {
    return SensorData(
      current: current ?? this.current,
      voltage: voltage ?? this.voltage,
      power: power ?? this.power,
      energy: energy ?? this.energy,
      isDeviceOn: isDeviceOn ?? this.isDeviceOn,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() {
    return 'SensorData(current: $current, voltage: $voltage, power: $power, energy: $energy, isDeviceOn: $isDeviceOn)';
  }
}

class PowerDataPoint {
  final DateTime time;
  final double power;

  PowerDataPoint({required this.time, required this.power});
}
