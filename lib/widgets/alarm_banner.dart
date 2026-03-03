import 'package:flutter/material.dart';
import '../services/alarm_service.dart';

class AlarmBanner extends StatefulWidget {
  final AlarmService alarmService;
  const AlarmBanner({super.key, required this.alarmService});

  @override
  State<AlarmBanner> createState() => _AlarmBannerState();
}

class _AlarmBannerState extends State<AlarmBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _flash;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _flash = Tween<double>(begin: 0.3, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDanger = widget.alarmService.alarmType == 'DANGER';
    final color = isDanger ? const Color(0xFFFF1744) : const Color(0xFFFF9800);

    return AnimatedBuilder(
      animation: _flash,
      builder: (_, __) => Container(
        width: double.infinity,
        color: color.withOpacity(_flash.value * 0.25),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(
              isDanger ? Icons.crisis_alert : Icons.warning_amber_rounded,
              color: color.withOpacity(_flash.value),
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isDanger ? 'DANGER ALERT - THREAT DETECTED' : 'WARNING - ALERT ACTIVE',
                    style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.alarmService.alarmMessage,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (!widget.alarmService.alarmMuted)
              GestureDetector(
                onTap: widget.alarmService.muteAlarm,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: color.withOpacity(0.4)),
                  ),
                  child: Text(
                    'MUTE',
                    style: TextStyle(
                      color: color,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: widget.alarmService.dismissAlarm,
              child: const Icon(Icons.close, color: Colors.white30, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}