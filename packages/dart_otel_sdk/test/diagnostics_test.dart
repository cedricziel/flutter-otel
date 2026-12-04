import 'dart:async';

import 'package:dart_otel_sdk/dart_otel_sdk.dart';
import 'package:test/test.dart';

import 'support/fake_span_exporter.dart';

void main() {
  test('export failures are reported through print, not dart:io stderr',
      () async {
    final printed = <String>[];
    final exporter = FakeSpanExporter()
      ..nextResult = const ExportResult.failure('boom');
    final processor =
        SimpleSpanProcessor(exporter, OTelResource(serviceName: 't'));

    await runZoned(
      () async {
        processor.onEnd(SpanData(
          name: 's',
          spanContext: SpanContext(
            traceId: generateTraceId(),
            spanId: generateSpanId(),
          ),
          startTime: DateTime.now(),
          endTime: DateTime.now(),
        ));
        await processor.forceFlush();
      },
      zoneSpecification: ZoneSpecification(
        print: (self, parent, zone, line) => printed.add(line),
      ),
    );

    expect(
        printed.single, startsWith('flutter_otel: span export failed: boom'));
  });
}
