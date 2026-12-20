import 'package:material_ui/material_ui.dart';
import 'package:hidroly/core/data/repositories/settings_repository_impl.dart';
import 'package:hidroly/core/domain/usecases/save_notification_settings_use_case.dart';
import 'package:hidroly/core/ui/state/notification_settings_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_settings_card_view_model.g.dart';

@riverpod
class NotificationSettingsCardViewModel
    extends _$NotificationSettingsCardViewModel {
  @override
  Future<NotificationSettingsState> build() async {
    final settingsRepository = ref.read(settingsRepositoryProvider);

    return NotificationSettingsState(
      wakeUpTime: await settingsRepository.readWakeUpTime(),
      sleepTime: await settingsRepository.readSleepTime(),
      notificationFrequency: await settingsRepository
          .readNotificationFrequency(),
    );
  }

  Future<void> saveSettings() async {
    final saveSettings = ref.read(saveNotificationSettingsUseCaseProvider);
    final settings = state.requireValue;

    state = await AsyncValue.guard(() async {
      await saveSettings.execute(
        wakeUpTime: settings.wakeUpTime,
        sleepTime: settings.sleepTime,
        notificationFrequency: settings.notificationFrequency,
      );
      return settings;
    });
  }

  Future<void> setWakeUpTime(TimeOfDay wakeUpTime, [bool persist = true]) {
    return _updateSettings(
      (settings) => settings.copyWith(wakeUpTime: wakeUpTime),
      persist,
    );
  }

  Future<void> setSleepTime(TimeOfDay sleepTime, [bool persist = true]) {
    return _updateSettings(
      (settings) => settings.copyWith(sleepTime: sleepTime),
      persist,
    );
  }

  Future<void> setNotificationFrequency(int frequency, [bool persist = true]) {
    return _updateSettings(
      (settings) => settings.copyWith(notificationFrequency: frequency),
      persist,
    );
  }

  Future<void> _updateSettings(
    NotificationSettingsState Function(NotificationSettingsState) update,
    bool persist,
  ) async {
    final currentSettings = state.requireValue;
    final updatedSettings = update(currentSettings);

    state = AsyncValue.data(updatedSettings);
    if (persist) await saveSettings();
  }
}
