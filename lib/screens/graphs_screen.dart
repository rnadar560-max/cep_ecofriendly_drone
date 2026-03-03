import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/sensor_service.dart';
import '../models/sensor_data.dart';

class GraphsScreen extends StatefulWidget {
  const GraphsScreen({super.key});

  @override
  State<GraphsScreen> createState() => _GraphsScreenState();
}

class _GraphsScreenState extends State<GraphsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SensorService>(
      builder: (context, service, _) {
        final history = service.recentHistory;

        return Scaffold(
          backgroundColor: const Color(0xFF050A18),
          appBar: AppBar(
            backgroundColor: const Color(0xFF050A18),
            title: const Text(
              'SENSOR GRAPHS',
              style: TextStyle(fontSize: 14, letterSpacing: 3),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFF00E5FF),
              indicatorWeight: 2,
              labelColor: const Color(0xFF00E5FF),
              unselectedLabelColor: Colors.white30,
              labelStyle: const TextStyle(fontSize: 9, letterSpacing: 1.5),
              tabs: const [
                Tab(text: 'SOIL & MOTION'),
                Tab(text: 'AIR QUALITY'),
                Tab(text: 'ENVIRONMENT'),
              ],
            ),
          ),
          body: history.isEmpty
              ? const Center(
            child: Text(
              'Collecting data...',
              style: TextStyle(color: Colors.white30),
            ),
          )
              : TabBarView(
            controller: _tabController,
            children: [
              _SoilMotionTab(history: history),
              _AirQualityTab(history: history),
              _EnvironmentTab(history: history),
            ],
          ),
        );
      },
    );
  }
}

class _SoilMotionTab extends StatelessWidget {
  final List<SensorData> history;
  const _SoilMotionTab({required this.history});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _ChartCard(
            title: 'SOIL MOISTURE',
            subtitle: 'Live reading • 0-100%',
            color: const Color(0xFF00BCD4),
            alertColor: Colors.red,
            icon: Icons.water_drop,
            history: history,
            valueSelector: (d) => d.soilMoisture,
            maxY: 100,
            alertThresholdLow: 20,
            alertThresholdHigh: 80,
          ),
          const SizedBox(height: 16),
          _ChartCard(
            title: 'MOTION INTENSITY',
            subtitle: 'Live reading • 0-100 units',
            color: const Color(0xFFAB47BC),
            alertColor: Colors.red,
            icon: Icons.sensors,
            history: history,
            valueSelector: (d) => d.motionIntensity,
            maxY: 100,
            alertThresholdHigh: 75,
          ),
        ],
      ),
    );
  }
}

class _AirQualityTab extends StatelessWidget {
  final List<SensorData> history;
  const _AirQualityTab({required this.history});

  @override
  Widget build(BuildContext context) {
    final latest = history.last;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // AQI Radial display
          _AQIRadialWidget(aqi: latest.airQualityIndex),
          const SizedBox(height: 16),
          _ChartCard(
            title: 'AIR QUALITY INDEX (AQI)',
            subtitle: 'Live reading • WHO standard',
            color: const Color(0xFF76FF03),
            alertColor: Colors.red,
            icon: Icons.air,
            history: history,
            valueSelector: (d) => d.airQualityIndex,
            maxY: 300,
            alertThresholdHigh: 150,
          ),
        ],
      ),
    );
  }
}

class _EnvironmentTab extends StatelessWidget {
  final List<SensorData> history;
  const _EnvironmentTab({required this.history});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _ChartCard(
            title: 'TEMPERATURE',
            subtitle: 'Live reading • Celsius',
            color: const Color(0xFFFF9800),
            alertColor: Colors.red,
            icon: Icons.thermostat,
            history: history,
            valueSelector: (d) => d.temperature,
            maxY: 50,
            alertThresholdHigh: 35,
          ),
          const SizedBox(height: 16),
          _ChartCard(
            title: 'HUMIDITY',
            subtitle: 'Live reading • %',
            color: const Color(0xFF29B6F6),
            alertColor: Colors.orange,
            icon: Icons.water,
            history: history,
            valueSelector: (d) => d.humidity,
            maxY: 100,
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  final Color alertColor;
  final IconData icon;
  final List<SensorData> history;
  final double Function(SensorData) valueSelector;
  final double maxY;
  final double? alertThresholdHigh;
  final double? alertThresholdLow;

  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.alertColor,
    required this.icon,
    required this.history,
    required this.valueSelector,
    required this.maxY,
    this.alertThresholdHigh,
    this.alertThresholdLow,
  });

  @override
  Widget build(BuildContext context) {
    final spots = history.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), valueSelector(e.value));
    }).toList();

    final latestValue = valueSelector(history.last);
    final isHighAlert = alertThresholdHigh != null && latestValue > alertThresholdHigh!;
    final isLowAlert = alertThresholdLow != null && latestValue < alertThresholdLow!;
    final isAlert = isHighAlert || isLowAlert;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1B2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isAlert ? alertColor.withOpacity(0.5) : color.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: isAlert ? alertColor : color, size: 18),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.9),
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.white.withOpacity(0.4),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                latestValue.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: isAlert ? alertColor : color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: Colors.white.withOpacity(0.05),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 35,
                      getTitlesWidget: (v, _) => Text(
                        v.toInt().toString(),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.3),
                          fontSize: 9,
                        ),
                      ),
                      interval: maxY / 4,
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (history.length - 1).toDouble(),
                minY: 0,
                maxY: maxY,
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    if (alertThresholdHigh != null)
                      HorizontalLine(
                        y: alertThresholdHigh!,
                        color: alertColor.withOpacity(0.4),
                        strokeWidth: 1,
                        dashArray: [4, 4],
                        label: HorizontalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          style: TextStyle(
                            color: alertColor.withOpacity(0.7),
                            fontSize: 8,
                          ),
                          labelResolver: (_) => 'ALERT',
                        ),
                      ),
                    if (alertThresholdLow != null)
                      HorizontalLine(
                        y: alertThresholdLow!,
                        color: alertColor.withOpacity(0.4),
                        strokeWidth: 1,
                        dashArray: [4, 4],
                      ),
                  ],
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.3,
                    color: isAlert ? alertColor : color,
                    barWidth: 2,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      checkToShowDot: (spot, _) => spot == spots.last,
                      getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                        radius: 4,
                        color: isAlert ? alertColor : color,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          (isAlert ? alertColor : color).withOpacity(0.3),
                          (isAlert ? alertColor : color).withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AQIRadialWidget extends StatelessWidget {
  final double aqi;
  const _AQIRadialWidget({required this.aqi});

  String get _category {
    if (aqi <= 50) return 'GOOD';
    if (aqi <= 100) return 'MODERATE';
    if (aqi <= 150) return 'SENSITIVE';
    if (aqi <= 200) return 'UNHEALTHY';
    if (aqi <= 300) return 'VERY UNHEALTHY';
    return 'HAZARDOUS';
  }

  Color get _color {
    if (aqi <= 50) return const Color(0xFF76FF03);
    if (aqi <= 100) return const Color(0xFFFFEB3B);
    if (aqi <= 150) return const Color(0xFFFF9800);
    if (aqi <= 200) return Colors.red;
    return const Color(0xFF9C27B0);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1B2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Text(
                  'CURRENT AQI',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withOpacity(0.4),
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  aqi.toStringAsFixed(0),
                  style: TextStyle(
                    fontSize: 60,
                    fontWeight: FontWeight.w900,
                    color: _color,
                    height: 1,
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _category,
                    style: TextStyle(
                      color: _color,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AQIScale(label: 'GOOD', range: '0-50', color: const Color(0xFF76FF03), current: aqi),
                _AQIScale(label: 'MODERATE', range: '51-100', color: const Color(0xFFFFEB3B), current: aqi),
                _AQIScale(label: 'SENSITIVE', range: '101-150', color: const Color(0xFFFF9800), current: aqi),
                _AQIScale(label: 'UNHEALTHY', range: '151-200', color: Colors.red, current: aqi),
                _AQIScale(label: 'HAZARDOUS', range: '201+', color: const Color(0xFF9C27B0), current: aqi),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AQIScale extends StatelessWidget {
  final String label;
  final String range;
  final Color color;
  final double current;

  const _AQIScale({
    required this.label,
    required this.range,
    required this.color,
    required this.current,
  });

  bool get _isActive {
    final parts = range.replaceAll('+', '-999').split('-');
    final low = double.parse(parts[0]);
    final high = double.parse(parts[1]);
    return current >= low && current <= high;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _isActive ? color : color.withOpacity(0.2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: _isActive ? color : Colors.white30,
              fontWeight: _isActive ? FontWeight.bold : FontWeight.normal,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}