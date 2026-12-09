import 'package:hidroly/core/domain/enums/health_connect_availability.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'health_connect_settings_state.freezed.dart';

@freezed
abstract class HealthConnectSettingsState with _$HealthConnectSettingsState {
  const factory HealthConnectSettingsState({
    @Default(HealthConnectAvailability.unavailable)
    HealthConnectAvailability availability,
    @Default(false) bool enabled,
    @Default(false) bool askForAppSettingsRedirect,
    @Default(false) bool isExporting,
  }) = _HealthConnectSettingsState;
}
