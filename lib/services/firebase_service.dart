import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:eta/utils/constants.dart';

class FirebaseService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  StreamSubscription<DatabaseEvent>? _currentSubscription;

  /// Stream current sensor value from /sensor/current
  Stream<double> streamCurrent() {
    return _database
        .ref(AppConstants.sensorCurrentPath)
        .onValue
        .map((event) {
      final value = event.snapshot.value;
      if (value is num) {
        return value.toDouble();
      }
      return 0.0;
    });
  }

  /// Get current energy value from /sensor/energy
  Future<double> getEnergy() async {
    try {
      final snapshot = await _database.ref(AppConstants.sensorEnergyPath).get();
      if (snapshot.exists && snapshot.value is num) {
        return (snapshot.value as num).toDouble();
      }
    } catch (e) {
      // Return 0 if error
    }
    return 0.0;
  }

  /// Write energy value to /sensor/energy
  Future<void> writeEnergy(double energy) async {
    try {
      await _database.ref(AppConstants.sensorEnergyPath).set(energy);
    } catch (e) {
      // Silently fail, will retry next cycle
    }
  }

  /// Write device toggle state to /sensor/deviceOn
  Future<void> writeDeviceToggle(bool isOn) async {
    try {
      await _database.ref(AppConstants.sensorTogglePath).set(isOn);
    } catch (e) {
      // Handle error
    }
  }

  /// Check connection state
  Stream<bool> connectionStream() {
    return _database.ref('.info/connected').onValue.map((event) {
      return event.snapshot.value == true;
    });
  }

  /// Clean up subscriptions
  void dispose() {
    _currentSubscription?.cancel();
  }
}
