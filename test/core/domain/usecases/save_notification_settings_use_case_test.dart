import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidroly/core/domain/repositories/settings_repository.dart';
import 'package:hidroly/core/domain/usecases/save_notification_settings_use_case.dart';
import 'package:hidroly/core/providers/translation_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../testing/infra/mock_notification_service.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

class FakeTranslationProvider extends TranslationProvider {
  @override
  String translate(String text) => text;
}

void main() {
  test('persists notification settings and schedules reminders', () async {
    final settingsRepository = MockSettingsRepository();
    final notificationService = MockNotificationService();
    final useCase = SaveNotificationSettingsUseCase(
      settingsRepository,
      notificationService,
      FakeTranslationProvider(),
    );
    const wakeUpTime = TimeOfDay(hour: 7, minute: 30);
    const sleepTime = TimeOfDay(hour: 22, minute: 15);

    when(
      () => settingsRepository.saveWakeUpTime(wakeUpTime),
    ).thenAnswer((_) async {});
    when(
      () => settingsRepository.saveSleepTime(sleepTime),
    ).thenAnswer((_) async {});
    when(
      () => settingsRepository.saveNotificationFrequency(3),
    ).thenAnswer((_) async {});
    when(
      () => notificationService.setUpScheduler(
        'notificationTitle',
        'notificationBody',
        3,
      ),
    ).thenAnswer((_) async {});

    await useCase.execute(
      wakeUpTime: wakeUpTime,
      sleepTime: sleepTime,
      notificationFrequency: 3,
    );

    verify(() => settingsRepository.saveWakeUpTime(wakeUpTime)).called(1);
    verify(() => settingsRepository.saveSleepTime(sleepTime)).called(1);
    verify(() => settingsRepository.saveNotificationFrequency(3)).called(1);
    verify(
      () => notificationService.setUpScheduler(
        'notificationTitle',
        'notificationBody',
        3,
      ),
    ).called(1);
  });
}
