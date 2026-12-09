import 'dart:async';

import 'package:hidroly/core/logging/app_logger.dart';

typedef HealthConnectSyncErrorCallback =
    void Function(Object error, StackTrace stackTrace);

void runHealthConnectSync<T>({
  required String operation,
  required Future<T> Function() synchronize,
  required HealthConnectSyncErrorCallback onError,
}) {
  unawaited(_runHealthConnectSync(operation, synchronize, onError));
}

Future<void> _runHealthConnectSync<T>(
  String operation,
  Future<T> Function() synchronize,
  HealthConnectSyncErrorCallback onError,
) async {
  try {
    await synchronize();
  } catch (error, stackTrace) {
    appLogger.e(
      'Health Connect $operation sync failed (${error.runtimeType})',
      stackTrace: stackTrace,
    );
    onError(error, stackTrace);
  }
}
