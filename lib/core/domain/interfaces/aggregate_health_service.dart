import 'package:hidroly/core/domain/enums/health_connect_availability.dart';

enum HealthConnectDeleteResult { deleted, skipped, failed }

abstract class AggregateHealthService {
  Future<HealthConnectAvailability> getAvailability();
  Future<void> initialize();
  Future<void> installHealthConnect();
  Future<bool> askForReadWritePermission();
  Future<bool> writeHydrationData(
    double waterAmountInMl,
    DateTime recordTime,
    String id,
  );
  Future<HealthConnectDeleteResult> deleteHydrationData(String clientRecordId);
  Future<bool> hasPermissions();
  Future<void> revokePermissions();
}
