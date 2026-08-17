import 'dart:async';

class FrictionEvent {
  final DateTime timestamp;
  final String fieldName;
  final double durationSeconds;
  final String description;

  FrictionEvent({
    required this.timestamp,
    required this.fieldName,
    required this.durationSeconds,
    required this.description,
  });

  @override
  String toString() {
    return "[FRICTION EVENT] Stall > ${durationSeconds.toStringAsFixed(1)}s on field '$fieldName' at ${timestamp.toIso8601String().substring(11, 19)}";
  }
}

/// Automated UI Friction Logger:
/// Flags a "friction event" if a user stalls for more than 5 seconds without interaction.
class UiFrictionTracker {
  Timer? _stallTimer;
  final String fieldName;
  final Function(FrictionEvent event) onFrictionDetected;
  final Duration stallThreshold;

  UiFrictionTracker({
    required this.fieldName,
    required this.onFrictionDetected,
    this.stallThreshold = const Duration(seconds: 5),
  });

  /// Called whenever user interacts with the input field (typing, focus)
  void onUserActivity() {
    _cancelTimer();
    _startTimer();
  }

  /// Stops tracking when user leaves field
  void dispose() {
    _cancelTimer();
  }

  void _startTimer() {
    _stallTimer = Timer(stallThreshold, () {
      final event = FrictionEvent(
        timestamp: DateTime.now(),
        fieldName: fieldName,
        durationSeconds: stallThreshold.inSeconds.toDouble(),
        description: "User hesitation / stall > 5 seconds detected without input interaction.",
      );
      onFrictionDetected(event);
    });
  }

  void _cancelTimer() {
    _stallTimer?.cancel();
    _stallTimer = null;
  }
}
