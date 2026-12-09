import 'package:hidroly/core/domain/enums/health_connect_availability.dart';
import 'package:hidroly/core/domain/interfaces/aggregate_health_service.dart';

class FakeHealthService implements AggregateHealthService {
  HealthConnectAvailability availability = HealthConnectAvailability.available;
  bool permissionsGranted = true;
  int installCalls = 0;
  final deletedHydrationRecordIds = <String>[];
  final writtenHydrationRecords =
      <({double amount, DateTime recordTime, String id})>[];
  Future<bool>? hasPermissionsOverride;
  Future<bool>? writeHydrationDataOverride;
  Future<HealthConnectDeleteResult>? deleteHydrationDataOverride;

  @override
  Future<HealthConnectAvailability> getAvailability() {
    return Future.value(availability);
  }

  @override
  Future<bool> askForReadWritePermission() {
    return Future.value(availability == HealthConnectAvailability.available);
  }

  @override
  Future<bool> hasPermissions() {
    if (hasPermissionsOverride != null) return hasPermissionsOverride!;

    return Future.value(
      availability == HealthConnectAvailability.available && permissionsGranted,
    );
  }

  @override
  Future<void> installHealthConnect() async {
    if (availability != HealthConnectAvailability.available) {
      installCalls++;
    }
  }

  @override
  Future<void> initialize() {
    return Future.value();
  }

  @override
  Future<void> revokePermissions() {
    return Future.value();
  }

  @override
  Future<bool> writeHydrationData(
    double waterAmount,
    DateTime recordTime,
    String id,
  ) {
    if (!permissionsGranted ||
        availability != HealthConnectAvailability.available) {
      return Future.value(false);
    }

    writtenHydrationRecords.add((
      amount: waterAmount,
      recordTime: recordTime,
      id: id,
    ));
    if (writeHydrationDataOverride != null) {
      return writeHydrationDataOverride!;
    }
    return Future.value(true);
  }

  @override
  Future<HealthConnectDeleteResult> deleteHydrationData(
    String clientRecordId,
  ) async {
    if (!await hasPermissions()) return HealthConnectDeleteResult.skipped;

    deletedHydrationRecordIds.add(clientRecordId);
    if (deleteHydrationDataOverride != null) {
      return await deleteHydrationDataOverride!;
    }
    return HealthConnectDeleteResult.deleted;
  }
}
