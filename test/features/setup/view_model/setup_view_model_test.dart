import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidroly/core/data/repositories/settings_repository_impl.dart';
import 'package:hidroly/core/domain/entities/person.dart';
import 'package:hidroly/core/domain/enums/unit_systems.dart';
import 'package:hidroly/core/domain/repositories/settings_repository.dart';
import 'package:hidroly/core/domain/value_objects/age.dart';
import 'package:hidroly/core/domain/value_objects/weight.dart';
import 'package:hidroly/core/providers/local_notification_service_provider.dart';
import 'package:hidroly/core/providers/translation_provider.dart';
import 'package:hidroly/features/setup/domain/usecases/complete_setup_use_case.dart';
import 'package:hidroly/features/setup/ui/state/setup_state.dart';
import 'package:hidroly/features/setup/ui/view_model/setup_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../testing/infra/mock_notification_service.dart';
import '../../../../testing/usecases/mock_complete_setup_use_case.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockTranslationProvider extends Mock implements TranslationProvider {}

void configureNotificationSettings({
  required MockSettingsRepository settingsRepository,
  required MockTranslationProvider translationProvider,
}) {
  when(
    () => settingsRepository.readWakeUpTime(),
  ).thenAnswer((_) async => const TimeOfDay(hour: 8, minute: 0));
  when(
    () => settingsRepository.readSleepTime(),
  ).thenAnswer((_) async => const TimeOfDay(hour: 21, minute: 0));
  when(
    () => settingsRepository.readNotificationFrequency(),
  ).thenAnswer((_) async => 2);
  when(() => settingsRepository.saveWakeUpTime(any())).thenAnswer((_) async {});
  when(() => settingsRepository.saveSleepTime(any())).thenAnswer((_) async {});
  when(
    () => settingsRepository.saveNotificationFrequency(any()),
  ).thenAnswer((_) async {});
  when(
    () => translationProvider.translate('notificationTitle'),
  ).thenReturn('title');
  when(
    () => translationProvider.translate('notificationBody'),
  ).thenReturn('body');
}

class ErrorSetupViewModel extends SetupViewModel {
  @override
  SetupState build() => SetupState.error('');
}

void main() {
  setUpAll(() {
    registerFallbackValue(Person(age: Age(25), weight: Weight.kg(75)));
    registerFallbackValue(UnitSystem.metric);
    registerFallbackValue(const TimeOfDay(hour: 0, minute: 0));
  });

  group('Setup View Model Tests', () {
    test('Returns clamp in the state if necessary', () async {
      final settingsRepository = MockSettingsRepository();
      final notificationService = MockNotificationService();
      final translationProvider = MockTranslationProvider();
      configureNotificationSettings(
        settingsRepository: settingsRepository,
        translationProvider: translationProvider,
      );
      final container = ProviderContainer.test(
        overrides: [
          completeSetupUseCaseProvider.overrideWithValue(MockCompleteSetupUseCase()),
          settingsRepositoryProvider.overrideWithValue(settingsRepository),
          localNotificationServiceProvider.overrideWithValue(notificationService),
          translationProviderProvider.overrideWithValue(translationProvider),
        ]
      );

      final mockUseCase = container.read(completeSetupUseCaseProvider);

      final hydrationGoal = Person(age: Age(25), weight: Weight.kg(150))
        .calculateHydrationGoalMl();

      when(() => mockUseCase.execute(any(), any()))
        .thenAnswer((_) async => hydrationGoal);

      await container.read(setupViewModelProvider.notifier).completeSetup("25", "150");
      final state = container.read(setupViewModelProvider);

      expect(state, equals(SetupState.done(dailyGoalClamped: true)));
    });

    test('Does not return clamp in the state if not necessary', () async {
      final settingsRepository = MockSettingsRepository();
      final notificationService = MockNotificationService();
      final translationProvider = MockTranslationProvider();
      configureNotificationSettings(
        settingsRepository: settingsRepository,
        translationProvider: translationProvider,
      );
      final container = ProviderContainer.test(
        overrides: [
          completeSetupUseCaseProvider.overrideWithValue(MockCompleteSetupUseCase()),
          settingsRepositoryProvider.overrideWithValue(settingsRepository),
          localNotificationServiceProvider.overrideWithValue(notificationService),
          translationProviderProvider.overrideWithValue(translationProvider),
        ]
      );

      final mockUseCase = container.read(completeSetupUseCaseProvider);

      final hydrationGoal = Person(age: Age(25), weight: Weight.kg(65))
        .calculateHydrationGoalMl();

      when(() => mockUseCase.execute(any(), any()))
        .thenAnswer((_) async => hydrationGoal);

      await container.read(setupViewModelProvider.notifier).completeSetup("25", "65");
      final state = container.read(setupViewModelProvider);

      expect(state, equals(SetupState.done(dailyGoalClamped: false)));
    });

    test(
      'Persists notification defaults and schedules reminders on completion',
      () async {
        final settingsRepository = MockSettingsRepository();
        final notificationService = MockNotificationService();
        final translationProvider = MockTranslationProvider();
        final mockUseCase = MockCompleteSetupUseCase();
        configureNotificationSettings(
          settingsRepository: settingsRepository,
          translationProvider: translationProvider,
        );
        final hydrationGoal = Person(
          age: Age(25),
          weight: Weight.kg(65),
        ).calculateHydrationGoalMl();

        when(
          () => mockUseCase.execute(any(), any()),
        ).thenAnswer((_) async => hydrationGoal);

        final container = ProviderContainer.test(
          overrides: [
            completeSetupUseCaseProvider.overrideWithValue(mockUseCase),
            settingsRepositoryProvider.overrideWithValue(settingsRepository),
            localNotificationServiceProvider.overrideWithValue(
              notificationService,
            ),
            translationProviderProvider.overrideWithValue(translationProvider),
          ],
        );

        await container
            .read(setupViewModelProvider.notifier)
            .completeSetup('25', '65');

        verify(
          () => settingsRepository.saveWakeUpTime(
            const TimeOfDay(hour: 8, minute: 0),
          ),
        ).called(1);
        verify(
          () => settingsRepository.saveSleepTime(
            const TimeOfDay(hour: 21, minute: 0),
          ),
        ).called(1);
        verify(() => settingsRepository.saveNotificationFrequency(2)).called(1);
        verify(
          () => notificationService.setUpScheduler('title', 'body', 2),
        ).called(1);
        expect(
          container.read(setupViewModelProvider),
          equals(SetupState.done(dailyGoalClamped: false)),
        );
      },
    );

    test('Goes to an error state if necessary', () async {
      final container = ProviderContainer.test(
        overrides: [
          completeSetupUseCaseProvider.overrideWithValue(MockCompleteSetupUseCase()),
        ]
      );

      final mockUseCase = container.read(completeSetupUseCaseProvider);

      
      when(() => mockUseCase.execute(any(), any()))
        .thenThrow(Exception(''));

      await container.read(setupViewModelProvider.notifier).completeSetup("25", "65");

      expect(container.read(setupViewModelProvider), equals(SetupState.error('Exception: ')));
    });

    test('enters Health Connect setup after notifications', () {
      final container = ProviderContainer.test();
      final setupViewModel = container.read(setupViewModelProvider.notifier);
      setupViewModel.goToNotificationsStage();
      setupViewModel.goToHealthConnectStage();

      expect(
        container.read(setupViewModelProvider),
        SetupState.healthConnect(),
      );
    });
  });
}
