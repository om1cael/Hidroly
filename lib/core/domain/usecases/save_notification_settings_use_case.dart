import 'package:material_ui/material_ui.dart';
import 'package:hidroly/core/data/repositories/settings_repository_impl.dart';
import 'package:hidroly/core/domain/interfaces/notification_service.dart';
import 'package:hidroly/core/domain/repositories/settings_repository.dart';
import 'package:hidroly/core/logging/app_logger.dart';
import 'package:hidroly/core/providers/local_notification_service_provider.dart';
import 'package:hidroly/core/providers/translation_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'save_notification_settings_use_case.g.dart';

@riverpod
SaveNotificationSettingsUseCase saveNotificationSettingsUseCase(Ref ref) {
  return SaveNotificationSettingsUseCase(
    ref.read(settingsRepositoryProvider),
    ref.read(localNotificationServiceProvider),
    ref.read(translationProviderProvider),
  );
}

class SaveNotificationSettingsUseCase {
  final SettingsRepository _settingsRepository;
  final NotificationService _notificationService;
  final TranslationProvider _translationProvider;

  const SaveNotificationSettingsUseCase(
    this._settingsRepository,
    this._notificationService,
    this._translationProvider,
  );

  Future<void> execute({
    required TimeOfDay wakeUpTime,
    required TimeOfDay sleepTime,
    required int notificationFrequency,
  }) async {
    try {
      await Future.wait([
        _settingsRepository.saveWakeUpTime(wakeUpTime),
        _settingsRepository.saveSleepTime(sleepTime),
        _settingsRepository.saveNotificationFrequency(notificationFrequency),
      ]);

      await _notificationService.setUpScheduler(
        _translationProvider.translate('notificationTitle'),
        _translationProvider.translate('notificationBody'),
        notificationFrequency,
      );
    } catch (error, stackTrace) {
      appLogger.e(
        'Saving notification settings failed (${error.runtimeType})',
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
