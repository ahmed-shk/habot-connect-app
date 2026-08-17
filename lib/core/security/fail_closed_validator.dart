import '../../features/lsa_verification/domain/models/lsa_profile_payload.dart';

class FailClosedSecurityResult {
  final bool isQuarantined;
  final String statusMessage;
  final List<String> complianceFailures;

  const FailClosedSecurityResult._({
    required this.isQuarantined,
    required this.statusMessage,
    required this.complianceFailures,
  });

  factory FailClosedSecurityResult.passed() {
    return const FailClosedSecurityResult._(
      isQuarantined: false,
      statusMessage: "Security Compliance Passed: Data clear for transmission.",
      complianceFailures: [],
    );
  }

  factory FailClosedSecurityResult.quarantined(List<String> failures) {
    return FailClosedSecurityResult._(
      isQuarantined: true,
      statusMessage: "FAIL-CLOSED GATEWAY ACTIVATED: Payload quarantined due to compliance failure(s). Execution halted.",
      complianceFailures: failures,
    );
  }
}

/// Enforces Fail-Closed Security:
/// Immediately quarantines data and halts execution if any compliance check or field response returns null/invalid.
class FailClosedValidator {
  static FailClosedSecurityResult validate(LsaProfilePayload payload) {
    final List<String> failures = [];

    if (payload.fullName.trim().isEmpty) {
      failures.add("Field 'fullName' is null or empty");
    }

    if (payload.email.trim().isEmpty || !payload.email.contains('@')) {
      failures.add("Field 'email' is invalid or missing domain");
    }

    if (payload.lsaLicenseNumber.trim().isEmpty) {
      failures.add("Field 'lsaLicenseNumber' is missing");
    }

    if (payload.specialization.trim().isEmpty) {
      failures.add("Field 'specialization' is empty");
    }

    if (failures.isNotEmpty) {
      return FailClosedSecurityResult.quarantined(failures);
    }

    return FailClosedSecurityResult.passed();
  }
}
