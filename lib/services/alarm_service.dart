import 'package:flutter/foundation.dart';
import '../models/sensor_data.dart';

class AlarmService extends ChangeNotifier {
  bool _isAlarming = false;
  String _alarmMessage = '';
  String _alarmType = '';
  bool _alarmMuted = false;

  bool get isAlarming => _isAlarming && !_alarmMuted;
  bool get isAlarmTriggered => _isAlarming;
  String get alarmMessage => _alarmMessage;
  String get alarmType => _alarmType;
  bool get alarmMuted => _alarmMuted;

  void checkAlerts(SensorData data) {
    if (data.isAnyAlert) {
      List<String> alerts = [];
      String type = 'WARNING';

      if (data.isSoilMoistureAlert) {
        alerts.add(data.soilMoisture < 20
            ? 'SOIL CRITICALLY DRY (${data.soilMoisture.toStringAsFixed(1)}%)'
            : 'SOIL WATERLOGGED (${data.soilMoisture.toStringAsFixed(1)}%)');
      }
      if (data.isMotionAlert) {
        alerts.add('HIGH MOTION DETECTED (${data.motionIntensity.toStringAsFixed(1)})');
        type = 'DANGER';
      }
      if (data.isAirQualityAlert) {
        alerts.add('POOR AIR QUALITY - AQI ${data.airQualityIndex.toStringAsFixed(0)}');
        if (data.airQualityIndex > 200) type = 'DANGER';
      }

      _isAlarming = true;
      _alarmType = type;
      _alarmMessage = alerts.join(' | ');
      notifyListeners();
    } else {
      if (_isAlarming) {
        _isAlarming = false;
        _alarmMuted = false;
        _alarmMessage = '';
        notifyListeners();
      }
    }
  }

  void muteAlarm() {
    _alarmMuted = true;
    notifyListeners();
  }

  void dismissAlarm() {
    _isAlarming = false;
    _alarmMuted = false;
    _alarmMessage = '';
    notifyListeners();
  }
}