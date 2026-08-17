import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';

/// Injects mandatory metadata headers required by HabotConnect data governance:
/// - `trace_id`: Universally Unique Identifier (UUID v4)
/// - `logic_hash`: SHA-256 hash string verifying codebase & execution integrity
class MetadataHeaderInjector {
  static const Uuid _uuid = Uuid();
  static const String _logicSecret = "HabotConnect_Byt_Standard_v1.0_SecurityGate";

  /// Generates outbound metadata headers for API HTTP requests
  static Map<String, String> generateOutboundHeaders({
    required String actionName,
    Map<String, dynamic>? payload,
  }) {
    final String traceId = _uuid.v4();

    // Compute SHA-256 hash of action name, logic secret, and payload
    final String payloadString = payload != null ? jsonEncode(payload) : '';
    final String rawLogic = "$actionName:$_logicSecret:$payloadString";
    final String logicHash = sha256.convert(utf8.encode(rawLogic)).toString();

    return {
      'Content-Type': 'application/json',
      'trace_id': traceId,
      'logic_hash': logicHash,
      'X-Habot-Byt-Version': '1.0.0',
    };
  }
}
