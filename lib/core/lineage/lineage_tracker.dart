/// Validates data lineage to eliminate orphan data.
/// Enforces non-null predecessor_id before allowing API payloads to fire.
class LineageCheckResult {
  final bool isValid;
  final String? predecessorId;
  final String message;

  const LineageCheckResult._({
    required this.isValid,
    this.predecessorId,
    required this.message,
  });

  factory LineageCheckResult.passed(String predecessorId) {
    return LineageCheckResult._(
      isValid: true,
      predecessorId: predecessorId,
      message: "Data Lineage Verified: Valid predecessor_id [$predecessorId]",
    );
  }

  factory LineageCheckResult.failedMissingLineage() {
    return LineageCheckResult._(
      isValid: false,
      predecessorId: null,
      message: "HALTED: Missing predecessor_id (Orphan Data Detected). Payload blocked from firing.",
    );
  }
}

class LineageTracker {
  /// Verifies that predecessor_id is non-null and valid.
  static LineageCheckResult verifyPredecessorLineage(String? predecessorId) {
    if (predecessorId == null || predecessorId.trim().isEmpty) {
      return LineageCheckResult.failedMissingLineage();
    }
    return LineageCheckResult.passed(predecessorId);
  }
}
