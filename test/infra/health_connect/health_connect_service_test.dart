import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:hidroly/core/domain/enums/health_connect_availability.dart';
import 'package:hidroly/core/domain/interfaces/aggregate_health_service.dart';
import 'package:hidroly/infra/health_connect/health_connect_service.dart';

class FakeHealth extends Fake implements Health {
  HealthConnectSdkStatus? status = HealthConnectSdkStatus.sdkAvailable;
  bool? permissionsGranted = true;
  Object? revokeError;
  int configureCalls = 0;
  int installCalls = 0;
  int requestAuthorizationCalls = 0;
  int hasPermissionsCalls = 0;
  int writeCalls = 0;
  int deleteCalls = 0;
  int revokeCalls = 0;
  bool deleteResult = true;

  @override
  Future<HealthConnectSdkStatus?> getHealthConnectSdkStatus() async => status;

  @override
  Future<void> configure() async {
    configureCalls++;
  }

  @override
  Future<void> installHealthConnect() async {
    installCalls++;
  }

  @override
  Future<bool> requestAuthorization(
    List<HealthDataType> types, {
    List<HealthDataAccess>? permissions,
  }) async {
    requestAuthorizationCalls++;
    return true;
  }

  @override
  Future<bool?> hasPermissions(
    List<HealthDataType> types, {
    List<HealthDataAccess>? permissions,
  }) async {
    hasPermissionsCalls++;
    return permissionsGranted;
  }

  @override
  Future<bool> writeHealthData({
    required double value,
    HealthDataUnit? unit,
    required HealthDataType type,
    required DateTime startTime,
    String? clientRecordId,
    double? clientRecordVersion,
    DateTime? endTime,
    RecordingMethod recordingMethod = RecordingMethod.automatic,
  }) async {
    writeCalls++;
    return true;
  }

  @override
  Future<bool> deleteByClientRecordId({
    required HealthDataType dataTypeKey,
    required String clientRecordId,
    String? recordId,
  }) async {
    deleteCalls++;
    return deleteResult;
  }

  @override
  Future<void> revokePermissions() async {
    revokeCalls++;
    if (revokeError != null) throw revokeError!;
  }
}

void main() {
  late FakeHealth health;
  late HealthConnectService service;

  setUp(() {
    health = FakeHealth();
    service = HealthConnectService(health);
  });

  group('getAvailability', () {
    test('maps all SDK statuses and treats null as unavailable', () async {
      health.status = HealthConnectSdkStatus.sdkAvailable;
      expect(
        await service.getAvailability(),
        HealthConnectAvailability.available,
      );

      health.status =
          HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired;
      expect(
        await service.getAvailability(),
        HealthConnectAvailability.updateRequired,
      );

      health.status = HealthConnectSdkStatus.sdkUnavailable;
      expect(
        await service.getAvailability(),
        HealthConnectAvailability.unavailable,
      );

      health.status = null;
      expect(
        await service.getAvailability(),
        HealthConnectAvailability.unavailable,
      );
    });
  });

  test(
    'configures only when available and installs for either unavailable status',
    () async {
      health.status = HealthConnectSdkStatus.sdkAvailable;
      await service.initialize();
      await service.installHealthConnect();
      expect(health.configureCalls, 1);
      expect(health.installCalls, 0);

      health.status = HealthConnectSdkStatus.sdkUnavailable;
      await service.initialize();
      await service.installHealthConnect();
      expect(health.configureCalls, 1);
      expect(health.installCalls, 1);

      health.status =
          HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired;
      await service.initialize();
      await service.installHealthConnect();
      expect(health.configureCalls, 1);
      expect(health.installCalls, 2);
    },
  );

  test(
    'allows installation but blocks sync when a provider update is required',
    () async {
      health.status =
          HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired;

      expect(await service.askForReadWritePermission(), isFalse);
      expect(
        await service.writeHydrationData(250, DateTime(2026), 'record'),
        isFalse,
      );
      expect(
        await service.deleteHydrationData('record'),
        HealthConnectDeleteResult.skipped,
      );
      await service.installHealthConnect();

      expect(health.installCalls, 1);
      expect(health.requestAuthorizationCalls, 0);
      expect(health.hasPermissionsCalls, 0);
      expect(health.writeCalls, 0);
      expect(health.deleteCalls, 0);
    },
  );

  test('does not request permissions or sync when unavailable', () async {
    health.status = HealthConnectSdkStatus.sdkUnavailable;

    expect(await service.askForReadWritePermission(), isFalse);
    expect(
      await service.writeHydrationData(250, DateTime(2026), 'record'),
      isFalse,
    );
    expect(
      await service.deleteHydrationData('record'),
      HealthConnectDeleteResult.skipped,
    );
    await service.revokePermissions();

    expect(health.requestAuthorizationCalls, 0);
    expect(health.hasPermissionsCalls, 0);
    expect(health.writeCalls, 0);
    expect(health.deleteCalls, 0);
    expect(health.revokeCalls, 0);
  });

  test('does not write or delete without granted permissions', () async {
    health.permissionsGranted = false;

    expect(
      await service.writeHydrationData(250, DateTime(2026), 'record'),
      isFalse,
    );
    expect(
      await service.deleteHydrationData('record'),
      HealthConnectDeleteResult.skipped,
    );

    expect(health.hasPermissionsCalls, 2);
    expect(health.writeCalls, 0);
    expect(health.deleteCalls, 0);
  });

  test('stops syncing immediately after permissions are revoked', () async {
    expect(await service.hasPermissions(), isTrue);

    await service.revokePermissions();

    expect(await service.hasPermissions(), isFalse);
    expect(
      await service.writeHydrationData(250, DateTime(2026), 'record'),
      isFalse,
    );
    expect(
      await service.deleteHydrationData('record'),
      HealthConnectDeleteResult.skipped,
    );

    expect(health.revokeCalls, 1);
    expect(health.hasPermissionsCalls, 1);
    expect(health.writeCalls, 0);
    expect(health.deleteCalls, 0);
  });

  test('does not disable syncing if permission revocation fails', () async {
    health.revokeError = StateError('revoke failed');

    await expectLater(service.revokePermissions(), throwsStateError);

    expect(await service.hasPermissions(), isTrue);
    expect(
      await service.writeHydrationData(250, DateTime(2026), 'record'),
      isTrue,
    );
    expect(health.writeCalls, 1);
  });

  test('reports failed Health Connect record deletion', () async {
    health.deleteResult = false;

    expect(
      await service.deleteHydrationData('record'),
      HealthConnectDeleteResult.failed,
    );
    expect(health.deleteCalls, 1);
  });

  test(
    'clears the session disable flag when revocation is unavailable',
    () async {
      await service.revokePermissions();
      expect(await service.hasPermissions(), isFalse);

      health.status = HealthConnectSdkStatus.sdkUnavailable;
      await service.revokePermissions();
      health.status = HealthConnectSdkStatus.sdkAvailable;

      expect(await service.hasPermissions(), isTrue);
    },
  );

  test('configures the Health API before requesting permission', () async {
    expect(await service.askForReadWritePermission(), isTrue);

    expect(health.configureCalls, 1);
    expect(health.requestAuthorizationCalls, 1);
    expect(await service.hasPermissions(), isTrue);
  });
}
