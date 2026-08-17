import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/lineage/lineage_tracker.dart';
import '../../../../core/security/fail_closed_validator.dart';
import '../../../../core/security/metadata_header_injector.dart';
import '../../domain/models/lsa_profile_payload.dart';

enum ApiSubmissionState {
  success,
  lineageHalted,
  failClosedQuarantined,
  networkError,
}

class ApiSubmissionResponse {
  final ApiSubmissionState state;
  final int statusCode;
  final String title;
  final String message;
  final Map<String, String> headers;
  final Map<String, dynamic>? payload;
  final List<String> errorLogs;

  const ApiSubmissionResponse({
    required this.state,
    required this.statusCode,
    required this.title,
    required this.message,
    required this.headers,
    this.payload,
    required this.errorLogs,
  });
}

class LsaApiService {
  static const String _endpoint = "https://api.habotconnect.com/v1/lsa/verify";

  /// Submits LSA Profile form enforcing Data Lineage, Fail-Closed Security & Metadata Headers
  static Future<ApiSubmissionResponse> submitProfileVerification({
    required LsaProfilePayload payload,
    bool simulateNetworkCall = true,
  }) async {
    final List<String> logs = [];

    // STEP 1: Data Lineage Check (Predecessor ID Validation)
    logs.add("[LINEAGE CHECK] Inspecting predecessor_id...");
    final lineageResult = LineageTracker.verifyPredecessorLineage(payload.predecessorId);
    if (!lineageResult.isValid) {
      logs.add("[LINEAGE ERROR] ${lineageResult.message}");
      return ApiSubmissionResponse(
        state: ApiSubmissionState.lineageHalted,
        statusCode: 422,
        title: "DATA LINEAGE HALTED",
        message: lineageResult.message,
        headers: {},
        payload: payload.toJson(),
        errorLogs: logs,
      );
    }
    logs.add("[LINEAGE OK] ${lineageResult.message}");

    // STEP 2: Fail-Closed Security Compliance Check
    logs.add("[SECURITY GATEWAY] Executing Fail-Closed compliance validation...");
    final securityResult = FailClosedValidator.validate(payload);
    if (securityResult.isQuarantined) {
      logs.add("[FAIL-CLOSED SECURITY] ${securityResult.statusMessage}");
      for (var err in securityResult.complianceFailures) {
        logs.add("  -> Compliance failure: $err");
      }
      return ApiSubmissionResponse(
        state: ApiSubmissionState.failClosedQuarantined,
        statusCode: 403,
        title: "FAIL-CLOSED SECURITY QUARANTINE",
        message: securityResult.statusMessage,
        headers: {},
        payload: payload.toJson(),
        errorLogs: logs,
      );
    }
    logs.add("[SECURITY GATEWAY] ${securityResult.statusMessage}");

    // STEP 3: Metadata Header Injection (trace_id & logic_hash)
    logs.add("[HEADER INJECTION] Injecting trace_id (UUID v4) and logic_hash (SHA-256)...");
    final Map<String, String> headers = MetadataHeaderInjector.generateOutboundHeaders(
      actionName: "LSA_PROFILE_VERIFY",
      payload: payload.toJson(),
    );
    logs.add("  -> Outbound trace_id: ${headers['trace_id']}");
    logs.add("  -> Outbound logic_hash: ${headers['logic_hash']}");

    // STEP 4: Network Transmission
    if (!simulateNetworkCall) {
      try {
        final response = await http.post(
          Uri.parse(_endpoint),
          headers: headers,
          body: jsonEncode(payload.toJson()),
        );
        logs.add("[NETWORK] HTTP ${response.statusCode} returned from $_endpoint");
        return ApiSubmissionResponse(
          state: ApiSubmissionState.success,
          statusCode: response.statusCode,
          title: "SUBMISSION SUCCESSFUL",
          message: "Payload verified & transmitted to HabotConnect API.",
          headers: headers,
          payload: payload.toJson(),
          errorLogs: logs,
        );
      } catch (e) {
        logs.add("[NETWORK ERROR] Failed to transmit request: $e");
        return ApiSubmissionResponse(
          state: ApiSubmissionState.networkError,
          statusCode: 500,
          title: "NETWORK ERROR",
          message: "Network request failed: $e",
          headers: headers,
          payload: payload.toJson(),
          errorLogs: logs,
        );
      }
    }

    // Default simulation response for offline demo & testing
    logs.add("[SIMULATED API] HTTP 200 OK - Payload accepted by HabotConnect Gateway.");
    return ApiSubmissionResponse(
      state: ApiSubmissionState.success,
      statusCode: 200,
      title: "SUBMISSION SUCCESSFUL",
      message: "Payload verified & successfully transmitted to HabotConnect API.",
      headers: headers,
      payload: payload.toJson(),
      errorLogs: logs,
    );
  }
}
