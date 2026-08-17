import 'package:flutter/material.dart';
import '../../../byt/byt_app_bar.dart';
import '../../../byt/byt_friction_banner.dart';
import '../../../byt/byt_input_field.dart';
import '../../../byt/byt_primary_button.dart';
import '../../../byt/byt_security_log_card.dart';
import '../../../byt/byt_status_badge.dart';
import '../../../core/friction/ui_friction_tracker.dart';
import '../data/api/lsa_api_service.dart';
import '../domain/models/lsa_profile_payload.dart';

class LsaVerificationScreen extends StatefulWidget {
  const LsaVerificationScreen({super.key});

  @override
  State<LsaVerificationScreen> createState() => _LsaVerificationScreenState();
}

class _LsaVerificationScreenState extends State<LsaVerificationScreen> {
  // Form Controllers
  final TextEditingController _fullNameController =
      TextEditingController(text: "Dr. Eleanor Vance");
  final TextEditingController _emailController =
      TextEditingController(text: "eleanor.vance@habotconnect.com");
  final TextEditingController _phoneController =
      TextEditingController(text: "+1 (555) 234-5678");
  final TextEditingController _licenseController =
      TextEditingController(text: "LSA-LIC-904218");
  final TextEditingController _specializationController =
      TextEditingController(text: "Autism & Dyslexia Support");
  final TextEditingController _experienceController =
      TextEditingController(text: "7");

  // Test Case Switcher Mode
  // 1 = Valid Submission
  // 2 = Missing Lineage (predecessor_id = null)
  // 3 = Fail-Closed Security Error (invalid/null compliance data)
  int _selectedTestCaseMode = 1;
  String? _predecessorId = "PRED_LSA_89412";

  // System States
  bool _isSubmitting = false;
  ApiSubmissionResponse? _lastApiResponse;
  final List<FrictionEvent> _frictionLogs = [];

  // Friction Trackers
  late final UiFrictionTracker _nameFrictionTracker;
  late final UiFrictionTracker _emailFrictionTracker;

  @override
  void initState() {
    super.initState();
    _initFrictionTrackers();
  }

  void _initFrictionTrackers() {
    _nameFrictionTracker = UiFrictionTracker(
      fieldName: "Full Name",
      onFrictionDetected: _handleFrictionEvent,
    );
    _emailFrictionTracker = UiFrictionTracker(
      fieldName: "Email Address",
      onFrictionDetected: _handleFrictionEvent,
    );
  }

  void _handleFrictionEvent(FrictionEvent event) {
    if (mounted) {
      setState(() {
        _frictionLogs.insert(0, event);
      });
    }
  }

  void _onInputActivity(UiFrictionTracker tracker) {
    tracker.onUserActivity();
  }

  void _setTestCaseMode(int mode) {
    setState(() {
      _selectedTestCaseMode = mode;
      _lastApiResponse = null;

      if (mode == 1) {
        // Mode 1: Valid Submission
        _predecessorId = "PRED_LSA_89412";
        _fullNameController.text = "Dr. Eleanor Vance";
        _emailController.text = "eleanor.vance@habotconnect.com";
        _licenseController.text = "LSA-LIC-904218";
        _specializationController.text = "Autism & Dyslexia Support";
      } else if (mode == 2) {
        // Mode 2: Missing Lineage (predecessor_id is NULL)
        _predecessorId = null;
        _fullNameController.text = "Dr. Eleanor Vance";
        _emailController.text = "eleanor.vance@habotconnect.com";
        _licenseController.text = "LSA-LIC-904218";
        _specializationController.text = "Autism & Dyslexia Support";
      } else if (mode == 3) {
        // Mode 3: Fail-Closed Security Error (Invalid/Empty compliance data)
        _predecessorId = "PRED_LSA_89412";
        _fullNameController.text = ""; // Empty string triggers fail-closed quarantine
        _emailController.text = "invalid_email_format";
        _licenseController.text = "";
        _specializationController.text = "";
      }
    });
  }

  Future<void> _handleSubmit() async {
    setState(() {
      _isSubmitting = true;
    });

    final payload = LsaProfilePayload(
      predecessorId: _predecessorId,
      fullName: _fullNameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      lsaLicenseNumber: _licenseController.text,
      specialization: _specializationController.text,
      yearsExperience: int.tryParse(_experienceController.text) ?? 0,
    );

    final response = await LsaApiService.submitProfileVerification(
      payload: payload,
      simulateNetworkCall: true,
    );

    if (mounted) {
      setState(() {
        _isSubmitting = false;
        _lastApiResponse = response;
      });
    }
  }

  @override
  void dispose() {
    _nameFrictionTracker.dispose();
    _emailFrictionTracker.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _licenseController.dispose();
    _specializationController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: const BytAppBar(
        title: "LSA Profile Verification",
        subtitle: "HabotConnect Security & Data Governance Gateway",
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Test Case Mode Switcher Bar
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "TEST CASE MODE SWITCHER: ",
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                          letterSpacing: 0.5,
                        ),
                      ),
                      Expanded(child: BytStatusBadge(state: _lastApiResponse?.state)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildModeChip(
                          mode: 1,
                          label: "1. Valid Mode",
                          color: const Color(0xFF16A34A),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildModeChip(
                          mode: 2,
                          label: "2. Missing Lineage",
                          color: const Color(0xFFD97706),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildModeChip(
                          mode: 3,
                          label: "3. Fail-Closed Error",
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Real-Time Friction Events Banner
            BytFrictionBanner(
              frictionEvents: _frictionLogs,
              onClearLogs: () {
                setState(() {
                  _frictionLogs.clear();
                });
              },
            ),

            const SizedBox(height: 14),

            // Main LSA Profile Form Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_user_outlined, color: Color(0xFF0EA5E9), size: 20),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          "LSA Assistant Verification Payload",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _predecessorId != null ? "Lineage ID: $_predecessorId" : "Lineage: NULL",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                          color: _predecessorId != null ? const Color(0xFF0EA5E9) : const Color(0xFFEF4444),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  BytInputField(
                    label: "Full Name (Primary Input)",
                    hintText: "Enter full legal name",
                    controller: _fullNameController,
                    prefixIcon: const Icon(Icons.person_outline, size: 18),
                    onChanged: () => _onInputActivity(_nameFrictionTracker),
                  ),
                  const SizedBox(height: 12),
                  BytInputField(
                    label: "Email Address",
                    hintText: "example@habotconnect.com",
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(Icons.email_outlined, size: 18),
                    onChanged: () => _onInputActivity(_emailFrictionTracker),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: BytInputField(
                          label: "Phone Number",
                          hintText: "+1 (555) ...",
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: BytInputField(
                          label: "LSA License #",
                          hintText: "LSA-LIC-...",
                          controller: _licenseController,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: BytInputField(
                          label: "Specialization Domain",
                          hintText: "e.g. Autism Support",
                          controller: _specializationController,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: BytInputField(
                          label: "Experience (Yrs)",
                          hintText: "7",
                          controller: _experienceController,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  BytPrimaryButton(
                    label: "Execute Verification Gateway Request",
                    isLoading: _isSubmitting,
                    onTap: _handleSubmit,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Security Audit & Header Inspector Card
            BytSecurityLogCard(response: _lastApiResponse),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildModeChip({
    required int mode,
    required String label,
    required Color color,
  }) {
    final isSelected = _selectedTestCaseMode == mode;
    return GestureDetector(
      onTap: () => _setTestCaseMode(mode),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? color : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? color : color.withValues(alpha: 0.3),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : color,
          ),
        ),
      ),
    );
  }
}
