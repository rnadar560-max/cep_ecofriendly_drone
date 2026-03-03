import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../services/sensor_service.dart';
import '../models/sensor_data.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SensorService>(
      builder: (context, service, _) {
        if (service.isLoading) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Color(0xFF00E5FF)),
                SizedBox(height: 16),
                Text(
                  'Connecting to drone...',
                  style: TextStyle(color: Colors.white54, letterSpacing: 2),
                ),
              ],
            ),
          );
        }

        final data = service.latest;

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: const Color(0xFF050A18),
              expandedHeight: 80,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: service.isConnected
                            ? const Color(0xFF76FF03)
                            : Colors.red,
                        boxShadow: [
                          BoxShadow(
                            color: service.isConnected
                                ? const Color(0xFF76FF03).withOpacity(0.8)
                                : Colors.red.withOpacity(0.8),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'LIVE DASHBOARD',
                      style: TextStyle(
                        fontSize: 14,
                        letterSpacing: 3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (data != null)
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Main gauges row
                    Row(
                      children: [
                        Expanded(
                          child: _CircularGauge(
                            label: 'SOIL MOISTURE',
                            value: data.soilMoisture,
                            max: 100,
                            unit: '%',
                            color: _soilColor(data.soilMoisture),
                            icon: Icons.water_drop,
                            isAlert: data.isSoilMoistureAlert,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _CircularGauge(
                            label: 'MOTION',
                            value: data.motionIntensity,
                            max: 100,
                            unit: 'u',
                            color: _motionColor(data.motionIntensity),
                            icon: Icons.sensors,
                            isAlert: data.isMotionAlert,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // AQI full width
                    _AQICard(data: data),
                    const SizedBox(height: 12),
                    // Temp & Humidity row
                    Row(
                      children: [
                        Expanded(
                          child: _MetricCard(
                            label: 'TEMPERATURE',
                            value: '${data.temperature.toStringAsFixed(1)}°C',
                            icon: Icons.thermostat,
                            color: data.temperature > 35
                                ? Colors.red
                                : const Color(0xFFFF9800),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MetricCard(
                            label: 'HUMIDITY',
                            value: '${data.humidity.toStringAsFixed(1)}%',
                            icon: Icons.air,
                            color: const Color(0xFF29B6F6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Status summary
                    _StatusCard(data: data),
                    const SizedBox(height: 80),
                  ]),
                ),
              )
            else
              const SliverFillRemaining(
                child: Center(
                  child: Text(
                    'Waiting for data...',
                    style: TextStyle(color: Colors.white30),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Color _soilColor(double v) {
    if (v < 20 || v > 80) return Colors.red;
    if (v < 40 || v > 70) return const Color(0xFFFF9800);
    return const Color(0xFF76FF03);
  }

  Color _motionColor(double v) {
    if (v > 75) return Colors.red;
    if (v > 50) return const Color(0xFFFF9800);
    return const Color(0xFF00E5FF);
  }
}

class _CircularGauge extends StatelessWidget {
  final String label;
  final double value;
  final double max;
  final String unit;
  final Color color;
  final IconData icon;
  final bool isAlert;

  const _CircularGauge({
    required this.label,
    required this.value,
    required this.max,
    required this.unit,
    required this.color,
    required this.icon,
    required this.isAlert,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1B2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isAlert ? Colors.red.withOpacity(0.7) : color.withOpacity(0.3),
          width: isAlert ? 1.5 : 1,
        ),
        boxShadow: isAlert
            ? [
          BoxShadow(
            color: Colors.red.withOpacity(0.2),
            blurRadius: 12,
            spreadRadius: 2,
          )
        ]
            : [],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: Colors.white.withOpacity(0.5),
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 100,
            height: 100,
            child: CustomPaint(
              painter: _GaugePainter(
                value: value / max,
                color: color,
                isAlert: isAlert,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: color, size: 18),
                    const SizedBox(height: 4),
                    Text(
                      value.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    Text(
                      unit,
                      style: TextStyle(
                        fontSize: 10,
                        color: color.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isAlert) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                '⚠ ALERT',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 9,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double value;
  final Color color;
  final bool isAlert;

  _GaugePainter({required this.value, required this.color, required this.isAlert});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    // Background arc
    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi * 0.75,
      pi * 1.5,
      false,
      bgPaint,
    );

    // Value arc
    final valuePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    if (isAlert) {
      valuePaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    }

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi * 0.75,
      pi * 1.5 * value.clamp(0, 1),
      false,
      valuePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _AQICard extends StatelessWidget {
  final SensorData data;
  const _AQICard({required this.data});

  Color get _aqiColor {
    final aqi = data.airQualityIndex;
    if (aqi <= 50) return const Color(0xFF76FF03);
    if (aqi <= 100) return const Color(0xFFFFEB3B);
    if (aqi <= 150) return const Color(0xFFFF9800);
    if (aqi <= 200) return Colors.red;
    return const Color(0xFF9C27B0);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1B2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (data.isAirQualityAlert ? Colors.red : _aqiColor).withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.air, color: _aqiColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'AIR QUALITY INDEX',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white.withOpacity(0.5),
                  letterSpacing: 2,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _aqiColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _aqiColor.withOpacity(0.5)),
                ),
                child: Text(
                  data.airQualityStatus,
                  style: TextStyle(
                    color: _aqiColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                data.airQualityIndex.toStringAsFixed(0),
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: _aqiColor,
                  height: 1,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'AQI',
                  style: TextStyle(
                    color: _aqiColor.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // AQI scale bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (data.airQualityIndex / 300).clamp(0, 1),
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(_aqiColor),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0 GOOD', style: TextStyle(fontSize: 8, color: Colors.white30)),
              Text('150 UNHEALTHY', style: TextStyle(fontSize: 8, color: Colors.white30)),
              Text('300 HAZARDOUS', style: TextStyle(fontSize: 8, color: Colors.white30)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1B2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.white.withOpacity(0.4),
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final SensorData data;
  const _StatusCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1B2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SYSTEM STATUS',
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withOpacity(0.4),
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          _StatusRow('Soil', data.soilMoistureStatus, data.isSoilMoistureAlert),
          _StatusRow('Motion', data.motionStatus, data.isMotionAlert),
          _StatusRow('Air Quality', data.airQualityStatus, data.isAirQualityAlert),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final String label;
  final String status;
  final bool isAlert;

  const _StatusRow(this.label, this.status, this.isAlert);

  @override
  Widget build(BuildContext context) {
    final color = isAlert ? Colors.red : const Color(0xFF76FF03);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [BoxShadow(color: color.withOpacity(0.6), blurRadius: 4)],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const Spacer(),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}