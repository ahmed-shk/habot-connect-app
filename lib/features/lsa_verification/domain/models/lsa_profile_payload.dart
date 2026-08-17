/// Domain payload for Learning Support Assistant (LSA) Profile Verification
class LsaProfilePayload {
  final String? predecessorId; // Required for Data Lineage validation
  final String fullName;
  final String email;
  final String phone;
  final String lsaLicenseNumber;
  final String specialization;
  final int yearsExperience;

  const LsaProfilePayload({
    this.predecessorId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.lsaLicenseNumber,
    required this.specialization,
    required this.yearsExperience,
  });

  Map<String, dynamic> toJson() {
    return {
      'predecessor_id': predecessorId,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'lsa_license_number': lsaLicenseNumber,
      'specialization': specialization,
      'years_experience': yearsExperience,
    };
  }
}
