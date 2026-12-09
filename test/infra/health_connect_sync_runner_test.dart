import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hidroly/infra/health_connect/health_connect_sync_runner.dart';

void main() {
  test('logs sanitized sync failures and reports them to the caller', () async {
    final logLines = <String>[];
    final reportedFailure = Completer<Object>();

    await runZoned(
      () async {
        runHealthConnectSync(
          operation: 'water write',
          synchronize: () =>
              Future<bool>.error(StateError('private Health Connect detail')),
          onError: (error, _) => reportedFailure.complete(error),
        );

        expect(await reportedFailure.future, isA<StateError>());
      },
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => logLines.add(line),
      ),
    );

    final logOutput = logLines.join('\n');
    expect(logOutput, contains('Health Connect water write sync failed'));
    expect(logOutput, contains('StateError'));
    expect(logOutput, isNot(contains('private Health Connect detail')));
  });
}
