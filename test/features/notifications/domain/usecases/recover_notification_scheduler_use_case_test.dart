import 'package:flutter_test/flutter_test.dart';
import 'package:hidroly/core/domain/entities/day.dart';
import 'package:hidroly/core/domain/interfaces/notification_service.dart';
import 'package:hidroly/core/domain/repositories/day_repository.dart';
import 'package:hidroly/core/domain/repositories/settings_repository.dart';
import 'package:hidroly/core/domain/value_objects/water.dart';
import 'package:hidroly/features/notifications/domain/usecases/recover_notification_scheduler_use_case.dart';
import 'package:mocktail/mocktail.dart';

class MockDayRepository extends Mock implements DayRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockNotificationService extends Mock implements NotificationService {}

void main() {
  late MockDayRepository dayRepository;
  late MockSettingsRepository settingsRepository;
  late MockNotificationService notificationService;
  late RecoverNotificationSchedulerUseCase useCase;

  setUp(() {
    dayRepository = MockDayRepository();
    settingsRepository = MockSettingsRepository();
    notificationService = MockNotificationService();
    useCase = RecoverNotificationSchedulerUseCase(
      dayRepository,
      settingsRepository,
      notificationService,
    );
  });

  test('does not schedule reminders before setup is complete', () async {
    when(() => dayRepository.readAll()).thenAnswer((_) async => []);

    await useCase.execute('title', 'body');

    verifyNever(() => notificationService.isSchedulerScheduled());
    verifyNever(() => notificationService.setUpScheduler(any(), any(), any()));
  });

  test(
    'schedules reminders when setup is complete and the task is missing',
    () async {
      when(() => dayRepository.readAll()).thenAnswer(
        (_) async => [
          Day(dailyGoal: Water.ml(2000), createdAt: DateTime(2026, 12, 9)),
        ],
      );
      when(
        () => notificationService.isSchedulerScheduled(),
      ).thenAnswer((_) async => false);
      when(
        () => settingsRepository.readNotificationFrequency(),
      ).thenAnswer((_) async => 3);

      await useCase.execute('title', 'body');

      verify(
        () => notificationService.setUpScheduler('title', 'body', 3),
      ).called(1);
    },
  );

  test('leaves an existing task unchanged', () async {
    when(() => dayRepository.readAll()).thenAnswer(
      (_) async => [
        Day(dailyGoal: Water.ml(2000), createdAt: DateTime(2026, 12, 9)),
      ],
    );
    when(
      () => notificationService.isSchedulerScheduled(),
    ).thenAnswer((_) async => true);

    await useCase.execute('title', 'body');

    verifyNever(() => settingsRepository.readNotificationFrequency());
    verifyNever(() => notificationService.setUpScheduler(any(), any(), any()));
  });
}
