class SensorData {
  final DateTime timestamp;
  final double soilMoisture;    // 0 - 100%
  final double motionIntensity; // 0 - 100 (units)
  final double airQualityIndex; // 0 - 500 AQI scale
  final double temperature;     // Celsius
  final double humidity;        // 0 - 100%

  SensorData({
    required this.timestamp,
    required this.soilMoisture,
    required this.motionIntensity,
    required this.airQualityIndex,
    required this.temperature,
    required this.humidity,
  });

  bool get isSoilMoistureAlert => soilMoisture < 20 || soilMoisture > 80;
  bool get isMotionAlert => motionIntensity > 75;
  bool get isAirQualityAlert => airQualityIndex > 150;
  bool get isAnyAlert => isSoilMoistureAlert || isMotionAlert || isAirQualityAlert;

  String get soilMoistureStatus {
    if (soilMoisture < 20) return 'CRITICALLY DRY';
    if (soilMoisture < 40) return 'DRY';
    if (soilMoisture < 60) return 'OPTIMAL';
    if (soilMoisture < 80) return 'MOIST';
    return 'WATERLOGGED';
  }

  String get airQualityStatus {
    if (airQualityIndex <= 50) return 'GOOD';
    if (airQualityIndex <= 100) return 'MODERATE';
    if (airQualityIndex <= 150) return 'SENSITIVE';
    if (airQualityIndex <= 200) return 'UNHEALTHY';
    if (airQualityIndex <= 300) return 'VERY UNHEALTHY';
    return 'HAZARDOUS';
  }

  String get motionStatus {
    if (motionIntensity < 20) return 'CALM';
    if (motionIntensity < 50) return 'LOW ACTIVITY';
    if (motionIntensity < 75) return 'MODERATE';
    return 'HIGH ACTIVITY';
  }

  Map<String, String> get recommendations {
    Map<String, String> recs = {};

    if (soilMoisture < 20) {
      recs['Soil'] = '⚠️ Immediate irrigation required. Soil is critically dry.';
    } else if (soilMoisture < 40) {
      recs['Soil'] = '💧 Schedule irrigation soon. Soil moisture below optimal.';
    } else if (soilMoisture > 80) {
      recs['Soil'] = '🚨 Stop irrigation! Risk of root rot due to waterlogging.';
    } else {
      recs['Soil'] = '✅ Soil moisture is optimal. No action required.';
    }

    if (airQualityIndex > 200) {
      recs['Air'] = '🚨 HAZARDOUS air quality! Evacuate area immediately.';
    } else if (airQualityIndex > 150) {
      recs['Air'] = '⚠️ Unhealthy air detected. Minimize outdoor exposure.';
    } else if (airQualityIndex > 100) {
      recs['Air'] = '😷 Sensitive groups should limit outdoor activity.';
    } else {
      recs['Air'] = '✅ Air quality is acceptable. Normal operations.';
    }

    if (motionIntensity > 75) {
      recs['Motion'] = '🚨 High motion detected! Possible intrusion or wildlife.';
    } else if (motionIntensity > 50) {
      recs['Motion'] = '⚠️ Moderate activity detected. Monitor the area.';
    } else {
      recs['Motion'] = '✅ Area is calm. No suspicious movement detected.';
    }

    return recs;
  }
}