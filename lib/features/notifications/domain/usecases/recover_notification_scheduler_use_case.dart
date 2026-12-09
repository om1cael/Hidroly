import 'package:hidroly/core/data/repositories/day_repository_impl.dart';
import 'package:hidroly/core/data/repositories/settings_repository_impl.dart';
import 'package:hidroly/core/domain/interfaces/notification_service.dart';
import 'package:hidroly/core/domain/repositories/day_repository.dart';
import 'package:hidroly/core/domain/repositories/settings_repository.dart';
import 'package:hidroly/core/providers/local_notification_service_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recover_notification_scheduler_use_case.g.dart';

@riverpod
RecoverNotificationSchedulerUseCase recoverNotificationSchedulerUseCase(
  Ref ref,
) {
  return RecoverNotificationSchedulerUseCase(
    ref.watch(dayRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
    ref.watch(localNotificationServiceProvider),
  );
}

class RecoverNotificationSchedulerUseCase {
  final DayRepository _dayRepository;
  final SettingsRepository _settingsRepository;
  final NotificationService _notificationService;

  const RecoverNotificationSchedulerUseCase(
    this._dayRepository,
    this._settingsRepository,
    this._notificationService,
  );

  Future<void> execute(String title, String body) async {
    if ((await _dayRepository.readAll()).isEmpty) return;
    if (await _notificationService.isSchedulerScheduled()) return;

    final frequency = await _settingsRepository.readNotificationFrequency();
    _notificationService.setUpScheduler(title, body, frequency);
  }
}
