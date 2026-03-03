import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/sensor_service.dart';
import '../models/sensor_data.dart';

class RecommendationsScreen extends StatelessWidget {
  const RecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SensorService>(
      builder: (context, service, _) {
        final data = service.latest;

        return CustomScrollView(
          slivers: [
            const SliverAppBar(
              backgroundColor: Color(0xFF050A18),
              pinned: true,
              title: Text(
                'AI INSIGHTS',
                style: TextStyle(fontSize: 14, letterSpacing: 3),
              ),
            ),
            if (data == null)
              const SliverFillRemaining(
                child: Center(
                  child: Text(
                    'Waiting for sensor data...',
                    style: TextStyle(color: Colors.white30),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _OverallStatusCard(data: data),
                    const SizedBox(height: 16),
                    ...data.recommendations.entries.map(
                          (e) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _RecommendationCard(
                          category: e.key,
                          recommendation: e.value,
                          data: data,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _ActionChecklist(data: data),
                    const SizedBox(height: 80),
                  ]),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OverallStatusCard extends StatelessWidget {
  final SensorData data;
  const _OverallStatusCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final alertCount = [
      data.isSoilMoistureAlert,
      data.isMotionAlert,
      data.isAirQualityAlert,
    ].where((e) => e).length;

    final color = alertCount == 0
        ? const Color(0xFF76FF03)
        : alertCount == 1
        ? const Color(0xFFFF9800)
        : Colors.red;

    final status = alertCount == 0
        ? 'ALL SYSTEMS NORMAL'
        : alertCount == 1
        ? '$alertCount ALERT DETECTED'
        : '$alertCount ALERTS DETECTED';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.15),
            const Color(0xFF0D1B2A),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.4), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              alertCount == 0 ? Icons.verified_rounded : Icons.warning_rounded,
              color: color,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  alertCount == 0
                      ? 'Drone is operating within safe parameters.'
                      : 'Immediate attention recommended for flagged sensors.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  final String category;
  final String recommendation;
  final SensorData data;

  const _RecommendationCard({
    required this.category,
    required this.recommendation,
    required this.data,
  });

  IconData get _icon {
    switch (category) {
      case 'Soil': return Icons.water_drop;
      case 'Air': return Icons.air;
      case 'Motion': return Icons.sensors;
      default: return Icons.info;
    }
  }

  Color get _color {
    switch (category) {
      case 'Soil':
        if (data.isSoilMoistureAlert) return Colors.red;
        return const Color(0xFF00BCD4);
      case 'Air':
        if (data.isAirQualityAlert) return Colors.red;
        return const Color(0xFF76FF03);
      case 'Motion':
        if (data.isMotionAlert) return Colors.red;
        return const Color(0xFFAB47BC);
      default: return Colors.white;
    }
  }

  bool get _isAlert {
    switch (category) {
      case 'Soil': return data.isSoilMoistureAlert;
      case 'Air': return data.isAirQualityAlert;
      case 'Motion': return data.isMotionAlert;
      default: return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1B2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isAlert ? Colors.red.withOpacity(0.4) : Colors.white.withOpacity(0.08),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_icon, color: _color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      category.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        color: _color,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    if (_isAlert) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          '⚠ ALERT',
                          style: TextStyle(color: Colors.red, fontSize: 8),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  recommendation,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.8),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionChecklist extends StatefulWidget {
  final SensorData data;
  const _ActionChecklist({required this.data});

  @override
  State<_ActionChecklist> createState() => _ActionChecklistState();
}

class _ActionChecklistState extends State<_ActionChecklist> {
  final Map<String, bool> _checked = {};

  List<Map<String, String>> get _actions {
    List<Map<String, String>> actions = [];
    if (widget.data.isSoilMoistureAlert) {
      if (widget.data.soilMoisture < 20) {
        actions.addAll([
          {'icon': '💧', 'task': 'Activate irrigation system in Zone A'},
          {'icon': '📋', 'task': 'Log soil moisture reading in field report'},
          {'icon': '🔍', 'task': 'Inspect crop roots for drought stress'},
        ]);
      } else {
        actions.addAll([
          {'icon': '🛑', 'task': 'Turn off irrigation pumps immediately'},
          {'icon': '🚿', 'task': 'Check drainage channels for blockage'},
          {'icon': '📋', 'task': 'Log waterlogging incident in report'},
        ]);
      }
    }
    if (widget.data.isMotionAlert) {
      actions.addAll([
        {'icon': '📸', 'task': 'Capture drone footage of detected movement'},
        {'icon': '📞', 'task': 'Alert field supervisor about intrusion'},
        {'icon': '🔒', 'task': 'Secure perimeter fence and gate'},
      ]);
    }
    if (widget.data.isAirQualityAlert) {
      actions.addAll([
        {'icon': '😷', 'task': 'Distribute PPE masks to field workers'},
        {'icon': '🏃', 'task': 'Evacuate workers from affected zone'},
        {'icon': '📊', 'task': 'File AQI alert report to authorities'},
      ]);
    }

    if (actions.isEmpty) {
      actions = [
        {'icon': '✅', 'task': 'Continue routine monitoring operations'},
        {'icon': '🔋', 'task': 'Check drone battery levels'},
        {'icon': '🗺️', 'task': 'Log daily patrol completion'},
      ];
    }

    return actions;
  }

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
          Row(
            children: [
              const Icon(Icons.checklist_rounded, color: Color(0xFF00E5FF), size: 18),
              const SizedBox(width: 8),
              Text(
                'ACTION CHECKLIST',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white.withOpacity(0.5),
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._actions.map((action) {
            final key = action['task']!;
            return InkWell(
              onTap: () => setState(() => _checked[key] = !(_checked[key] ?? false)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: _checked[key] == true
                              ? const Color(0xFF76FF03)
                              : Colors.white30,
                        ),
                        color: _checked[key] == true
                            ? const Color(0xFF76FF03).withOpacity(0.2)
                            : Colors.transparent,
                      ),
                      child: _checked[key] == true
                          ? const Icon(Icons.check, size: 14, color: Color(0xFF76FF03))
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Text(action['icon']!, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        action['task']!,
                        style: TextStyle(
                          fontSize: 12,
                          color: _checked[key] == true
                              ? Colors.white30
                              : Colors.white70,
                          decoration: _checked[key] == true
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}