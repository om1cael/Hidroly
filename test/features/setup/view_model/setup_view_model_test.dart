import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidroly/core/domain/entities/person.dart';
import 'package:hidroly/core/domain/enums/health_connect_availability.dart';
import 'package:hidroly/core/domain/enums/unit_systems.dart';
import 'package:hidroly/core/domain/value_objects/age.dart';
import 'package:hidroly/core/domain/value_objects/weight.dart';
import 'package:hidroly/features/setup/domain/usecases/complete_setup_use_case.dart';
import 'package:hidroly/features/setup/ui/state/setup_state.dart';
import 'package:hidroly/features/setup/ui/view_model/setup_view_model.dart';
import 'package:hidroly/infra/health_connect/health_connect_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../testing/fake_health_service.dart';
import '../../../../testing/usecases/mock_complete_setup_use_case.dart';

class DelayedAvailabilityHealthService extends FakeHealthService {
  final Completer<HealthConnectAvailability> availabilityRequest =
      Completer<HealthConnectAvailability>();

  @override
  Future<HealthConnectAvailability> getAvailability() =>
      availabilityRequest.future;
}

class ErrorSetupViewModel extends SetupViewModel {
  @override
  SetupState build() => SetupState.error('');
}

void main() {
  setUpAll(() {
    registerFallbackValue(Person(age: Age(25), weight: Weight.kg(75)));
    registerFallbackValue(UnitSystem.metric);
  });

  group('Setup View Model Tests', () {
    test('Returns clamp in the state if necessary', () async {
      final container = ProviderContainer.test(
        overrides: [
          completeSetupUseCaseProvider.overrideWithValue(MockCompleteSetupUseCase()),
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
      final container = ProviderContainer.test(
        overrides: [
          completeSetupUseCaseProvider.overrideWithValue(MockCompleteSetupUseCase()),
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

    test('skips Health Connect setup when the SDK is unavailable', () async {
      final fakeHealthService = FakeHealthService()
        ..availability = HealthConnectAvailability.unavailable;
      final mockUseCase = MockCompleteSetupUseCase();
      final container = ProviderContainer.test(
        overrides: [
          healthConnectServiceProvider.overrideWithValue(fakeHealthService),
          completeSetupUseCaseProvider.overrideWithValue(mockUseCase),
        ],
      );
      final hydrationGoal = Person(
        age: Age(25),
        weight: Weight.kg(65),
      ).calculateHydrationGoalMl();
      when(
        () => mockUseCase.execute(any(), any()),
      ).thenAnswer((_) async => hydrationGoal);

      final setupViewModel = container.read(setupViewModelProvider.notifier);
      setupViewModel.goToNotificationsStage();
      await setupViewModel.goToHealthConnectStage('25', '65');

      expect(
        container.read(setupViewModelProvider),
        SetupState.done(dailyGoalClamped: false),
      );
    });

    test('keeps Health Connect setup when an install is offered', () async {
      final fakeHealthService = FakeHealthService()
        ..availability = HealthConnectAvailability.updateRequired;
      final container = ProviderContainer.test(
        overrides: [
          healthConnectServiceProvider.overrideWithValue(fakeHealthService),
        ],
      );

      final setupViewModel = container.read(setupViewModelProvider.notifier);
      setupViewModel.goToNotificationsStage();
      await setupViewModel.goToHealthConnectStage('25', '65');

      expect(
        container.read(setupViewModelProvider),
        SetupState.healthConnect(),
      );
    });

    test('ignores repeated taps while checking availability', () async {
      final healthService = DelayedAvailabilityHealthService();
      final mockUseCase = MockCompleteSetupUseCase();
      final container = ProviderContainer.test(
        overrides: [
          healthConnectServiceProvider.overrideWithValue(healthService),
          completeSetupUseCaseProvider.overrideWithValue(mockUseCase),
        ],
      );
      final hydrationGoal = Person(
        age: Age(25),
        weight: Weight.kg(65),
      ).calculateHydrationGoalMl();
      when(
        () => mockUseCase.execute(any(), any()),
      ).thenAnswer((_) async => hydrationGoal);

      final setupViewModel = container.read(setupViewModelProvider.notifier);
      setupViewModel.goToNotificationsStage();
      final firstTap = setupViewModel.goToHealthConnectStage('25', '65');
      expect(
        container.read(setupViewModelProvider),
        SetupState.processing(),
      );

      await setupViewModel.goToHealthConnectStage('25', '65');
      healthService.availabilityRequest.complete(
        HealthConnectAvailability.unavailable,
      );
      await firstTap;

      verify(() => mockUseCase.execute(any(), any())).called(1);
      expect(
        container.read(setupViewModelProvider),
        SetupState.done(dailyGoalClamped: false),
      );
    });
  });
}
