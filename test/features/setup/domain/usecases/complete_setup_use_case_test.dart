import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidroly/core/domain/entities/day.dart';
import 'package:hidroly/core/domain/entities/person.dart';
import 'package:hidroly/core/domain/enums/unit_systems.dart';
import 'package:hidroly/core/domain/repositories/settings_repository.dart';
import 'package:hidroly/core/domain/usecases/save_notification_settings_use_case.dart';
import 'package:hidroly/core/domain/value_objects/age.dart';
import 'package:hidroly/core/domain/value_objects/weight.dart';
import 'package:hidroly/features/setup/domain/usecases/complete_setup_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../testing/repositories/mock_day_repository.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockSaveNotificationSettingsUseCase extends Mock
    implements SaveNotificationSettingsUseCase {}

class _FakeDay extends Fake implements Day {}

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeDay());
  });
  test('schedules saved notification settings when setup completes', () async {
    final dayRepository = MockDayRepository();
    final settingsRepository = MockSettingsRepository();
    final saveNotificationSettings = MockSaveNotificationSettingsUseCase();
    final useCase = CompleteSetupUseCase(
      dayRepository,
      settingsRepository,
      saveNotificationSettings,
    );
    const wakeUpTime = TimeOfDay(hour: 6, minute: 45);
    const sleepTime = TimeOfDay(hour: 21, minute: 30);
    final person = Person(age: Age(25), weight: Weight.kg(70));

    when(() => dayRepository.save(any())).thenAnswer((_) async => 1);
    when(
      () => settingsRepository.saveUnitSystem(UnitSystem.metric),
    ).thenAnswer((_) async {});
    when(
      () => settingsRepository.readWakeUpTime(),
    ).thenAnswer((_) async => wakeUpTime);
    when(
      () => settingsRepository.readSleepTime(),
    ).thenAnswer((_) async => sleepTime);
    when(
      () => settingsRepository.readNotificationFrequency(),
    ).thenAnswer((_) async => 2);
    when(
      () => saveNotificationSettings.execute(
        wakeUpTime: wakeUpTime,
        sleepTime: sleepTime,
        notificationFrequency: 2,
      ),
    ).thenAnswer((_) async {});

    await useCase.execute(person, UnitSystem.metric);

    verify(
      () => saveNotificationSettings.execute(
        wakeUpTime: wakeUpTime,
        sleepTime: sleepTime,
        notificationFrequency: 2,
      ),
    ).called(1);
  });
}
