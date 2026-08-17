import 'package:flutter/material.dart';
import '../core/friction/ui_friction_tracker.dart';

/// Byt Standard Component: Stateless UI Friction Logger Display Banner
class BytFrictionBanner extends StatelessWidget {
  final List<FrictionEvent> frictionEvents;
  final VoidCallback onClearLogs;

  const BytFrictionBanner({
    super.key,
    required this.frictionEvents,
    required this.onClearLogs,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFEDD5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 16, color: Color(0xFFEA580C)),
                  const SizedBox(width: 6),
                  Text(
                    "UI FRICTION LOGS (Stalls > 5s): ${frictionEvents.length}",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFC2410C),
                    ),
                  ),
                ],
              ),
              if (frictionEvents.isNotEmpty)
                InkWell(
                  onTap: onClearLogs,
                  child: const Text(
                    "Clear",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFEA580C),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (frictionEvents.isEmpty)
            const Text(
              "No UI hesitations flagged yet. (Stop typing on any field for > 5 seconds to test tracking).",
              style: TextStyle(fontSize: 11, color: Color(0xFF9A3412), fontStyle: FontStyle.italic),
            )
          else
            Column(
              children: frictionEvents.map((event) {
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, size: 13, color: Color(0xFFD97706)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          event.toString(),
                          style: const TextStyle(
                            fontSize: 11,
                            fontFamily: 'monospace',
                            color: Color(0xFF7C2D12),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
