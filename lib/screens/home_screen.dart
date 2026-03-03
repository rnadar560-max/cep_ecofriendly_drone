import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/sensor_service.dart';
import '../services/alarm_service.dart';
import 'dashboard_screen.dart';
import 'graphs_screen.dart';
import 'recommendations_screen.dart';
import '../widgets/alarm_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    GraphsScreen(),
    RecommendationsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SensorService>().connect();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<SensorService, AlarmService>(
      builder: (context, sensorService, alarmService, _) {
        if (sensorService.latest != null) {
          alarmService.checkAlerts(sensorService.latest!);
        }

        return Scaffold(
          backgroundColor: const Color(0xFF050A18),
          body: Column(
            children: [
              if (alarmService.isAlarmTriggered)
                AlarmBanner(alarmService: alarmService),
              Expanded(child: _screens[_currentIndex]),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0D1B2A),
              border: Border(
                top: BorderSide(
                  color: const Color(0xFF00E5FF).withOpacity(0.2),
                  width: 1,
                ),
              ),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (i) => setState(() => _currentIndex = i),
              backgroundColor: Colors.transparent,
              selectedItemColor: const Color(0xFF00E5FF),
              unselectedItemColor: Colors.white30,
              type: BottomNavigationBarType.fixed,
              selectedLabelStyle: const TextStyle(
                fontSize: 10,
                letterSpacing: 1,
                fontWeight: FontWeight.bold,
              ),
              unselectedLabelStyle: const TextStyle(fontSize: 10),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.dashboard),
                  label: 'DASHBOARD',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.show_chart),
                  label: 'GRAPHS',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.tips_and_updates),
                  label: 'INSIGHTS',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}