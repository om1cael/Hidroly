import 'package:hidroly/core/domain/enums/health_connect_availability.dart';
import 'package:hidroly/core/domain/interfaces/aggregate_health_service.dart';

class FakeHealthService implements AggregateHealthService {
  HealthConnectAvailability availability = HealthConnectAvailability.available;
  bool permissionsGranted = true;
  int installCalls = 0;
  final deletedHydrationRecordIds = <String>[];
  final writtenHydrationRecords =
      <({double amount, DateTime recordTime, String id})>[];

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
    return Future.value(
      availability == HealthConnectAvailability.available && permissionsGranted,
    );
  }

  @override
  Future<void> installHealthConnect() async {
    if (availability == HealthConnectAvailability.updateRequired) {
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
    return Future.value(true);
  }

  @override
  Future<void> deleteHydrationData(String clientRecordId) {
    if (!permissionsGranted ||
        availability != HealthConnectAvailability.available) {
      return Future.value();
    }

    deletedHydrationRecordIds.add(clientRecordId);
    return Future.value();
  }
}
