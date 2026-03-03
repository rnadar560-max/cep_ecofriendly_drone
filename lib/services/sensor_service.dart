import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/sensor_data.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  HOW TO CONNECT YOUR REAL DRONE:
//
//  Option A — WiFi (HTTP polling):
//    final response = await http.get(Uri.parse('http://192.168.4.1/sensors'));
//    final json = jsonDecode(response.body);
//
//  Option B — Bluetooth (HC-05 / HC-06):
//    Use package: flutter_bluetooth_serial
//    Parse comma-separated values from serial stream
//
//  Option C — WebSocket (best for real-time):
//    Use package: web_socket_channel
//    Receive continuous stream from drone ESP32
//
//  Replace the _generateFakeData() call inside _fetchData() with your method.
// ─────────────────────────────────────────────────────────────────────────────

class SensorService extends ChangeNotifier {
  // Internal state
  final List<SensorData> _history = [];
  SensorData? _latest;
  Timer? _timer;
  bool _isConnected = false;
  bool _isLoading = false;
  final Random _random = Random();

  // Smooth starting values for simulation
  double _soilMoisture = 45;
  double _motionIntensity = 10;
  double _airQuality = 65;
  double _temperature = 28;
  double _humidity = 55;

  // ── Getters ──────────────────────────────────────────────────────────────
  List<SensorData> get history => _history;
  SensorData? get latest => _latest;
  bool get isConnected => _isConnected;
  bool get isLoading => _isLoading;

  // Only last 60 readings shown in charts
  List<SensorData> get recentHistory =>
      _history.length > 60 ? _history.sublist(_history.length - 60) : _history;

  // ── Connect to drone ─────────────────────────────────────────────────────
  Future<void> connect() async {
    _isLoading = true;
    notifyListeners();

    // Simulated connection delay
    // Replace this with your actual BT/WiFi connection logic
    await Future.delayed(const Duration(seconds: 2));

    _isConnected = true;
    _isLoading = false;
    notifyListeners();

    // Poll every 2 seconds
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _fetchData());
    _fetchData(); // fetch immediately on connect
  }

  // ── Disconnect ───────────────────────────────────────────────────────────
  void disconnect() {
    _timer?.cancel();
    _isConnected = false;
    notifyListeners();
  }

  // ── Fetch / receive data ─────────────────────────────────────────────────
  void _fetchData() {
    // ── REPLACE THIS LINE with real drone data when ready ──
    final data = _generateFakeData();

    _history.add(data);
    _latest = data;
    notifyListeners();
  }

  // ── Simulated sensor data (smooth random walk) ───────────────────────────
  SensorData _generateFakeData() {
    // Gradual changes for realism
    _soilMoisture =
        (_soilMoisture + (_random.nextDouble() * 4 - 2)).clamp(5, 95);
    _motionIntensity =
        (_motionIntensity + (_random.nextDouble() * 10 - 4)).clamp(0, 100);
    _airQuality =
        (_airQuality + (_random.nextDouble() * 6 - 3)).clamp(10, 300);
    _temperature =
        (_temperature + (_random.nextDouble() * 0.4 - 0.2)).clamp(15, 45);
    _humidity =
        (_humidity + (_random.nextDouble() * 2 - 1)).clamp(20, 95);

    // Occasional spikes to trigger alarm (for demo/testing)
    if (_random.nextInt(30) == 0) {
      _motionIntensity = 85 + _random.nextDouble() * 15; // motion spike
    }
    if (_random.nextInt(50) == 0) {
      _airQuality = 180 + _random.nextDouble() * 100; // AQI spike
    }
    if (_random.nextInt(40) == 0) {
      _soilMoisture = 10 + _random.nextDouble() * 10; // dry soil spike
    }

    return SensorData(
      timestamp: DateTime.now(),
      soilMoisture: _soilMoisture,
      motionIntensity: _motionIntensity,
      airQualityIndex: _airQuality,
      temperature: _temperature,
      humidity: _humidity,
    );
  }

  // ── Cleanup ──────────────────────────────────────────────────────────────
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}