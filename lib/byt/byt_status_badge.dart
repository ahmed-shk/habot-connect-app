import 'package:flutter/material.dart';
import '../features/lsa_verification/data/api/lsa_api_service.dart';

/// Byt Standard Component: Stateless System Status & Data Lineage Badge
class BytStatusBadge extends StatelessWidget {
  final ApiSubmissionState? state;

  const BytStatusBadge({
    super.key,
    this.state,
  });

  @override
  Widget build(BuildContext context) {
    if (state == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFCBD5E1)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shield_outlined, size: 14, color: Color(0xFF64748B)),
            SizedBox(width: 6),
            Expanded(
              child: Text(
                "SECURITY GATEWAY: IDLE / READY",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF475569),
                  overflow: TextOverflow.ellipsis,

                ),
                maxLines: 1,
              ),
            ),
          ],
        ),
      );
    }

    switch (state!) {
      case ApiSubmissionState.success:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFDCFCE7),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFF86EFAC)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF15803D)),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  "VERIFIED & TRANSMITTED (HTTP 200)",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF166534),
                    overflow: TextOverflow.ellipsis,
                  ),
                  maxLines: 1,
                ),
              ),
            ],
          ),
        );

      case ApiSubmissionState.lineageHalted:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFFCD34D)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.link_off, size: 14, color: Color(0xFFB45309)),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  "HALTED: MISSING LINEAGE (PREDECESSOR_ID)",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF92400E),
                    overflow: TextOverflow.ellipsis,
                  ),
                  maxLines: 1,
                ),
              ),
            ],
          ),
        );

      case ApiSubmissionState.failClosedQuarantined:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFEE2E2),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFFCA5A5)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.gavel, size: 14, color: Color(0xFFB91C1C)),
              SizedBox(width: 6),
              Text(
                "FAIL-CLOSED: DATA QUARANTINED",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF991B1B),
                ),
              ),
            ],
          ),
        );

      case ApiSubmissionState.networkError:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFD1D5DB)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_off, size: 14, color: Color(0xFF4B5563)),
              SizedBox(width: 6),
              Text(
                "NETWORK TRANSMISSION ERROR",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF374151),
                ),
              ),
            ],
          ),
        );
    }
  }
}
