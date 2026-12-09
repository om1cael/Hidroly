import 'package:hidroly/core/domain/enums/health_connect_availability.dart';
import 'package:hidroly/core/ui/state/health_connect_settings_state.dart';
import 'package:hidroly/features/hydration/data/repositories/history_item_repository_impl.dart';
import 'package:hidroly/infra/health_connect/health_connect_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'health_connect_settings_card_view_model.g.dart';

@riverpod
class HealthConnectSettingsCardViewModel
    extends _$HealthConnectSettingsCardViewModel {
  @override
  Future<HealthConnectSettingsState> build() async {
    final healthConnectService = ref.read(healthConnectServiceProvider);
    final availability = await healthConnectService.getAvailability();

    return HealthConnectSettingsState(
      availability: availability,
      enabled:
          availability == HealthConnectAvailability.available &&
          await healthConnectService.hasPermissions(),
    );
  }

  Future<void> changeSyncState(bool enabled) async {
    state = await AsyncValue.guard(
      () async => state.requireValue.copyWith(askForAppSettingsRedirect: false),
    );

    if (enabled) {
      await handleSyncEnable();
    } else {
      await handleSyncDisabled();
    }
  }

  Future<void> handleSyncEnable() async {
    final healthConnectService = ref.read(healthConnectServiceProvider);
    if (await healthConnectService.getAvailability() !=
        HealthConnectAvailability.available) {
      ref.invalidateSelf();
      return;
    }

    final success = await healthConnectService.askForReadWritePermission();

    if (!success) {
      state = await AsyncValue.guard(
        () async =>
            state.requireValue.copyWith(askForAppSettingsRedirect: true),
      );
    }

    ref.invalidateSelf();
  }

  Future<void> handleSyncDisabled() async {
    await ref.read(healthConnectServiceProvider).revokePermissions();

    state = await AsyncValue.guard(
      () async => state.requireValue.copyWith(enabled: false),
    );
  }

  Future<void> installHealthConnect() async {
    await ref.read(healthConnectServiceProvider).installHealthConnect();
    ref.invalidateSelf();
  }

  Future<void> exportEntries() async {
    final healthConnectService = ref.read(healthConnectServiceProvider);
    if (!await healthConnectService.hasPermissions()) {
      throw StateError('Health Connect is not enabled or available');
    }

    final historyItems = await ref
        .read(historyItemRepositoryProvider)
        .readFromAllDays();

    state = AsyncValue.data(state.requireValue.copyWith(isExporting: true));

    try {
      for (final item in historyItems) {
        final written = await healthConnectService.writeHydrationData(
          double.parse(item.amount.ml.toString()),
          item.createdAt,
          item.id.toString(),
        );
        if (!written) {
          throw StateError('Failed to export hydration data to Health Connect');
        }
      }
    } catch (_) {
      rethrow;
    } finally {
      state = AsyncValue.data(state.requireValue.copyWith(isExporting: false));
    }
  }
}
