import 'package:hidroly/core/domain/entities/day.dart';
import 'package:hidroly/core/domain/interfaces/aggregate_health_service.dart';
import 'package:hidroly/features/hydration/data/repositories/hydration_repository_impl.dart';
import 'package:hidroly/features/hydration/domain/repositories/hydration_repository.dart';
import 'package:hidroly/infra/health_connect/health_connect_service.dart';
import 'package:hidroly/infra/health_connect/health_connect_sync_runner.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'add_water_usecase.g.dart';

@riverpod
AddWaterUsecase addWaterUsecase(Ref ref) {
  return AddWaterUsecase(
    ref.read(hydrationRepositoryProvider),
    ref.read(healthConnectServiceProvider),
  );
}

class AddWaterUsecase {
  final HydrationRepository _hydrationRepository;
  final AggregateHealthService _aggregateHealthService;

  AddWaterUsecase(this._hydrationRepository, this._aggregateHealthService);

  Future<void> execute(
    Day day,
    int amount, {
    int? cupId,
    required HealthConnectSyncErrorCallback onSyncError,
  }) async {
    final id = await _hydrationRepository.addWater(
      day.id,
      amount,
      cupId: cupId,
    );
    final now = DateTime.now();

    runHealthConnectSync(
      operation: 'water write',
      synchronize: () async {
        if (!await _aggregateHealthService.hasPermissions()) return;

        final wasWritten = await _aggregateHealthService.writeHydrationData(
          amount.toDouble(),
          DateTime(
            day.createdAt.year,
            day.createdAt.month,
            day.createdAt.day,
            now.hour,
            now.minute,
            now.second,
          ),
          id.toString(),
        );
        if (!wasWritten) {
          throw StateError('Health Connect did not accept the water record');
        }
      },
      onError: onSyncError,
    );
  }
}
