import 'package:flutter/material.dart';
import '../features/lsa_verification/data/api/lsa_api_service.dart';

/// Byt Standard Component: Stateless Security Audit & Metadata Header Inspector
class BytSecurityLogCard extends StatelessWidget {
  final ApiSubmissionResponse? response;

  const BytSecurityLogCard({
    super.key,
    this.response,
  });

  @override
  Widget build(BuildContext context) {
    if (response == null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline, size: 16, color: Color(0xFF64748B)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                "Submit form to inspect injected trace_id, logic_hash & lineage checks.",
                style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
            ),
          ],
        ),
      );
    }

    final isError = response!.state == ApiSubmissionState.lineageHalted ||
        response!.state == ApiSubmissionState.failClosedQuarantined ||
        response!.state == ApiSubmissionState.networkError;

    final cardBgColor = isError ? const Color(0xFFFFF1F2) : const Color(0xFFF0FDF4);
    final borderColor = isError ? const Color(0xFFFECDD3) : const Color(0xFFBBF7D0);
    final titleColor = isError ? const Color(0xFF9F1239) : const Color(0xFF166534);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  response!.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: titleColor,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: titleColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  "HTTP ${response!.statusCode}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            response!.message,
            style: TextStyle(fontSize: 12, color: titleColor),
          ),

          if (response!.headers.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text(
              "OUTBOUND METADATA HEADERS INJECTED:",
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: response!.headers.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(fontSize: 10, fontFamily: 'monospace'),
                        children: [
                          TextSpan(
                            text: "${entry.key}: ",
                            style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text: entry.value,
                            style: const TextStyle(color: Color(0xFFE2E8F0)),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          const SizedBox(height: 10),
          const Text(
            "EXECUTION AUDIT LOGS:",
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
          ),
          const SizedBox(height: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: response!.errorLogs.map((log) {
              return Text(
                log,
                style: const TextStyle(
                  fontSize: 10,
                  fontFamily: 'monospace',
                  color: Color(0xFF475569),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
