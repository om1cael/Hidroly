import 'package:health/health.dart';
import 'package:hidroly/core/domain/enums/health_connect_availability.dart';
import 'package:hidroly/core/domain/interfaces/aggregate_health_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'health_connect_service.g.dart';

@Riverpod(keepAlive: true)
AggregateHealthService healthConnectService(Ref ref) {
  return HealthConnectService(Health());
}

class HealthConnectService implements AggregateHealthService {
  Health healthInstance;
  bool _syncDisabledForSession = false;

  HealthConnectService(this.healthInstance);

  final types = [HealthDataType.WATER];
  final permissions = [HealthDataAccess.WRITE];

  @override
  Future<HealthConnectAvailability> getAvailability() async {
    final status = await healthInstance.getHealthConnectSdkStatus();

    return switch (status) {
      HealthConnectSdkStatus.sdkAvailable => .available,
      HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
        .updateRequired,
      HealthConnectSdkStatus.sdkUnavailable || null => .unavailable,
    };
  }

  @override
  Future<void> initialize() async {
    if (await getAvailability() != HealthConnectAvailability.available) return;

    await healthInstance.configure();
  }

  @override
  Future<void> installHealthConnect() async {
    if (await getAvailability() == HealthConnectAvailability.available) return;

    await healthInstance.installHealthConnect();
  }

  @override
  Future<bool> askForReadWritePermission() async {
    if (await getAvailability() != HealthConnectAvailability.available) {
      return false;
    }

    await healthInstance.configure();
    final granted = await healthInstance.requestAuthorization(
      types,
      permissions: permissions,
    );
    if (granted) _syncDisabledForSession = false;
    return granted;
  }

  @override
  Future<bool> writeHydrationData(
    double waterAmountInMl,
    DateTime recordTime,
    String id,
  ) async {
    if (!await hasPermissions()) return false;

    return await healthInstance.writeHealthData(
      value: waterAmountInMl / 1000,
      type: HealthDataType.WATER,
      startTime: recordTime,
      endTime: recordTime.add(Duration(seconds: 1)),
      clientRecordId: id,
      clientRecordVersion: 1,
    );
  }

  @override
  Future<HealthConnectDeleteResult> deleteHydrationData(
    String clientRecordId,
  ) async {
    if (!await hasPermissions()) return HealthConnectDeleteResult.skipped;

    final wasDeleted = await healthInstance.deleteByClientRecordId(
      dataTypeKey: HealthDataType.WATER,
      clientRecordId: clientRecordId,
    );
    return wasDeleted
        ? HealthConnectDeleteResult.deleted
        : HealthConnectDeleteResult.failed;
  }

  @override
  Future<void> revokePermissions() async {
    if (await getAvailability() != HealthConnectAvailability.available) {
      _syncDisabledForSession = false;
      return;
    }

    await healthInstance.revokePermissions();
    _syncDisabledForSession = true;
  }

  @override
  Future<bool> hasPermissions() async {
    if (_syncDisabledForSession) return false;

    if (await getAvailability() != HealthConnectAvailability.available) {
      return false;
    }

    return await healthInstance.hasPermissions(
          types,
          permissions: permissions,
        ) ??
        false;
  }
}
