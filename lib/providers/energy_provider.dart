import 'dart:async';
import 'package:flutter/material.dart';
import 'package:eta/models/sensor_data.dart';
import 'package:eta/services/firebase_service.dart';
import 'package:eta/services/notification_service.dart';
import 'package:eta/utils/constants.dart';
import 'package:eta/utils/helpers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EnergyProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  final NotificationService _notificationService = NotificationService();

  // State
  SensorData _sensorData = SensorData.empty();
  List<PowerDataPoint> _powerHistory = [];
  double _energyLimit = 10.0; // Default 10 kWh
  bool _isLimitExceeded = false;
  bool _isConnected = false;
  bool _isLoading = true;
  bool _deviceToggle = false;
  String? _error;
  bool _limitNotificationSent = false;

  // Subscriptions
  StreamSubscription? _currentSubscription;
  StreamSubscription? _connectionSubscription;
  DateTime? _lastReadingTime;

  // Getters
  SensorData get sensorData => _sensorData;
  List<PowerDataPoint> get powerHistory => _powerHistory;
  double get energyLimit => _energyLimit;
  bool get isLimitExceeded => _isLimitExceeded;
  bool get isConnected => _isConnected;
  bool get isLoading => _isLoading;
  bool get deviceToggle => _deviceToggle;
  String? get error => _error;
  double get limitPercentage =>
      (_sensorData.energy / _energyLimit).clamp(0.0, 1.5);

  // Stats
  double get avgPower {
    if (_powerHistory.isEmpty) return 0;
    return _powerHistory.map((p) => p.power).reduce((a, b) => a + b) /
        _powerHistory.length;
  }

  double get maxPower {
    if (_powerHistory.isEmpty) return 0;
    return _powerHistory.map((p) => p.power).reduce((a, b) => a > b ? a : b);
  }

  double get minPower {
    if (_powerHistory.isEmpty) return 0;
    return _powerHistory.map((p) => p.power).reduce((a, b) => a < b ? a : b);
  }

  /// Initialize provider - load saved limit and start listening
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Load saved limit
      final prefs = await SharedPreferences.getInstance();
      _energyLimit = prefs.getDouble('energy_limit') ?? 10.0;

      // Initialize notification service
      await _notificationService.initialize();

      // Load saved energy
      final savedEnergy = await _firebaseService.getEnergy();
      _sensorData = _sensorData.copyWith(energy: savedEnergy);

      // Listen to connection state
      _connectionSubscription =
          _firebaseService.connectionStream().listen((connected) {
        _isConnected = connected;
        if (!connected) {
          _error = 'No connection to server';
        } else {
          _error = null;
        }
        notifyListeners();
      });

      // Listen to current reading stream
      _currentSubscription =
          _firebaseService.streamCurrent().listen((current) {
        _onNewCurrentReading(current);
      }, onError: (e) {
        _error = 'Error reading sensor data: $e';
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      _error = 'Failed to initialize: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Handle new current reading from Firebase
  void _onNewCurrentReading(double current) {
    final now = DateTime.now();

    // Calculate power
    final power =
        Helpers.calculatePower(AppConstants.defaultVoltage, current);

    // Calculate energy increment
    double newEnergy = _sensorData.energy;
    if (_lastReadingTime != null) {
      final intervalSeconds = now.difference(_lastReadingTime!).inSeconds;
      if (intervalSeconds > 0 && intervalSeconds < 60) {
        newEnergy += Helpers.calculateEnergyIncrement(power, intervalSeconds);
      }
    }
    _lastReadingTime = now;

    // Update sensor data
    _sensorData = SensorData(
      current: current,
      voltage: AppConstants.defaultVoltage,
      energy: newEnergy,
      isDeviceOn: current > 0.05,
    );

    // Add to power history
    _powerHistory.add(PowerDataPoint(time: now, power: power));
    if (_powerHistory.length > AppConstants.maxGraphDataPoints) {
      _powerHistory.removeAt(0);
    }

    // Check energy limit
    _checkEnergyLimit();

    // Write energy back to Firebase periodically
    _firebaseService.writeEnergy(newEnergy);

    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  /// Check if energy limit exceeded
  void _checkEnergyLimit() {
    final exceeded = _sensorData.energy >= _energyLimit;
    if (exceeded && !_isLimitExceeded) {
      _isLimitExceeded = true;
      if (!_limitNotificationSent) {
        _notificationService.showLimitExceededNotification(
          currentEnergy: _sensorData.energy,
          limit: _energyLimit,
        );
        _limitNotificationSent = true;
      }
    } else if (!exceeded) {
      _isLimitExceeded = false;
      _limitNotificationSent = false;
    }
  }

  /// Set energy limit
  Future<void> setEnergyLimit(double limit) async {
    _energyLimit = limit;
    _limitNotificationSent = false;
    _checkEnergyLimit();
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('energy_limit', limit);
  }

  /// Toggle device
  Future<void> toggleDevice(bool value) async {
    _deviceToggle = value;
    notifyListeners();
    await _firebaseService.writeDeviceToggle(value);
  }

  /// Reset energy counter
  Future<void> resetEnergy() async {
    _sensorData = _sensorData.copyWith(energy: 0.0);
    _isLimitExceeded = false;
    _limitNotificationSent = false;
    _powerHistory.clear();
    notifyListeners();
    await _firebaseService.writeEnergy(0.0);
  }

  @override
  void dispose() {
    _currentSubscription?.cancel();
    _connectionSubscription?.cancel();
    _firebaseService.dispose();
    super.dispose();
  }
}
