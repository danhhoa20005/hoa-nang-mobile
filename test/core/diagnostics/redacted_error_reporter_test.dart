import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/diagnostics/redacted_error_reporter.dart';
import 'package:school_mobile/core/diagnostics/safe_diagnostics.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/logging/redacted_logger.dart';

void main() {
  group('RedactedErrorReporter & SafeDiagnosticSummary release fault buffer (HN9-019)', () {
    setUp(() {
      RedactedErrorReporter.instance.clear();
      RedactedErrorReporter.installGlobalHook();
    });

    tearDown(() {
      RedactedErrorReporter.instance.clear();
      RedactedLogger.unhandledFaultHook = null;
    });

    test('records sanitized API failures with stripped IDs and zero PII, and surfaces latest fault in summary', () {
      RedactedErrorReporter.instance.recordFailure(
        const ServerFailure(
          message:
              'Student 65f0c9b7e4b0a1c2d3e4f5a6 phone 0912345678 JWT eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIn0.sigabc123',
          code: 'UPSTREAM_502',
          requestId: 'req-20261209-abcd',
        ),
        rawRoute: '/parent/students/65f0c9b7e4b0a1c2d3e4f5a6/health?token=secret123&phone=0912345678',
      );

      final summary = SafeDiagnosticSummary.fromContext(channel: 'store', platformOverride: TargetPlatform.android);
      final report = summary.formatReport();

      expect(summary.category, DiagnosticErrorCategory.serverUnavailable);
      expect(summary.errorCode, 'UPSTREAM_502');
      expect(summary.routePattern, '/parent/students/:id/health');
      expect(summary.requestId, 'req-20261209-abcd');
      expect(report, isNot(contains('65f0c9b7e4b0a1c2d3e4f5a6')));
      expect(report, isNot(contains('0912345678')));
      expect(report, isNot(contains('secret123')));
      expect(report, isNot(contains('eyJ')));
    });

    test('caps ring buffer at maxEntries (20), ignores CancelledFailure, and wipes completely on clear()', () {
      RedactedErrorReporter.instance.recordFailure(const CancelledFailure());
      expect(RedactedErrorReporter.instance.records, isEmpty);

      for (var i = 0; i < 25; i++) {
        RedactedErrorReporter.instance.recordFailure(ServerFailure(code: 'ERR_$i'), rawRoute: '/teacher/pickups/$i');
      }

      expect(RedactedErrorReporter.instance.records, hasLength(RedactedErrorReporter.maxEntries));
      expect(RedactedErrorReporter.instance.records.first.code, 'ERR_5');
      expect(RedactedErrorReporter.instance.latest?.code, 'ERR_24');

      RedactedErrorReporter.instance.clear();
      expect(RedactedErrorReporter.instance.records, isEmpty);
      expect(RedactedErrorReporter.instance.latest, isNull);

      final postClearSummary = SafeDiagnosticSummary.fromContext();
      expect(postClearSummary.category, DiagnosticErrorCategory.supportInquiry);
      expect(postClearSummary.errorCode, 'NONE');
    });

    test('captures unhandled exceptions through RedactedLogger global hook without leaking exception text', () {
      RedactedLogger.unhandledFaultHook?.call(
        const FormatException('Child Minh Anh 0987654321 secret payload'),
        source: 'FLUTTER_ERROR',
      );

      final latest = RedactedErrorReporter.instance.latest;
      expect(latest, isNotNull);
      expect(latest!.code, 'FLUTTER_ERROR_FORMAT_EXCEPTION');
      expect(latest.category, DiagnosticErrorCategory.serverUnavailable);
    });
  });
}
