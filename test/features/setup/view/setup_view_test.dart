import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidroly/core/domain/entities/person.dart';
import 'package:hidroly/core/domain/enums/unit_systems.dart';
import 'package:hidroly/core/domain/value_objects/age.dart';
import 'package:hidroly/core/domain/value_objects/weight.dart';
import 'package:hidroly/core/data/repositories/settings_repository_impl.dart';
import 'package:hidroly/core/domain/repositories/settings_repository.dart';
import 'package:hidroly/core/providers/local_notification_service_provider.dart';
import 'package:hidroly/core/providers/translation_provider.dart';
import 'package:hidroly/infra/battery/battery_optimization_service.dart';
import 'package:hidroly/features/setup/domain/usecases/complete_setup_use_case.dart';
import 'package:hidroly/features/setup/ui/state/setup_state.dart';
import 'package:hidroly/features/setup/ui/view/setup_view.dart';
import 'package:hidroly/core/ui/components/number_input_form_field.dart';
import 'package:hidroly/features/setup/ui/view_model/setup_view_model.dart';
import 'package:hidroly/infra/health_connect/health_connect_service.dart';
import 'package:mocktail/mocktail.dart';
import '../../../../testing/infra/mock_notification_service.dart';
import '../../../../testing/fake_health_service.dart';
import '../../../../testing/usecases/mock_complete_setup_use_case.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class FakeSetupViewModel extends SetupViewModel {
  @override
  SetupState build() => SetupState.profile();
}

class FakeBatteryOptimizationService implements BatteryOptimizationService {
  @override
  bool get isSupported => true;

  @override
  Future<bool> isUnrestricted() async => false;

  @override
  Future<void> openBatterySettings() async {}
}

class FakeProcessingSetupViewModel extends FakeSetupViewModel {
  @override
  SetupState build() => SetupState.processing();
}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class FakeTranslationProvider extends TranslationProvider {
  @override
  String translate(String text) => text;
}

void main() {
  setUpAll(() {
    registerFallbackValue(Person(age: Age(25), weight: Weight.kg(75)));
    registerFallbackValue(UnitSystem.metric);
  });

  group('Setup View Test', () {
    Future<void> loadScreen(
      WidgetTester tester,
      ProviderContainer container, {
      bool localized = false,
    }) async {
      tester.view.devicePixelRatio = 1.0;
      await tester.binding.setSurfaceSize(const Size(1920, 1080));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      addTearDown(container.dispose);

      final app = localized
          ? EasyLocalization(
              supportedLocales: const [
                Locale('en', 'US'),
                Locale('de'),
                Locale('ru', 'RU'),
                Locale('uk', 'UA'),
              ],
              path: 'assets/translations',
              fallbackLocale: const Locale('en', 'US'),
              child: UncontrolledProviderScope(
                container: container,
                child: Builder(
                  builder: (context) => MaterialApp(
                    localizationsDelegates: context.localizationDelegates,
                    supportedLocales: context.supportedLocales,
                    locale: context.locale,
                    home: const SetupView(),
                  ),
                ),
              ),
            )
          : UncontrolledProviderScope(
              container: container,
              child: const MaterialApp(home: SetupView()),
            );

      await tester.pumpWidget(app);
      if (localized) {
        await tester.pumpAndSettle();
      } else {
        await tester.pump();
      }
    }

    testWidgets('Does not proceed if form is not valid', (tester) async {
      await loadScreen(tester, ProviderContainer());
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.byType(SetupView), findsOne);
    });

    testWidgets('Shows loading indicator when processing', (tester) async {
      await loadScreen(
        tester,
        ProviderContainer(
          overrides: [
            setupViewModelProvider.overrideWith(
              () => FakeProcessingSetupViewModel(),
            ),
          ],
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOne);
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('Shows error dialog', (tester) async {
      final mockUseCase = MockCompleteSetupUseCase();
      when(
        () => mockUseCase.execute(any(), any()),
      ).thenAnswer((_) async => throw Exception());

      await loadScreen(
        tester,
        ProviderContainer(
          overrides: [
            completeSetupUseCaseProvider.overrideWithValue(mockUseCase),
          ],
        ),
      );

      await tester.enterText(
        find.widgetWithText(NumberInputFormField, 'age'),
        '18',
      );
      await tester.enterText(
        find.widgetWithText(NumberInputFormField, 'weight'),
        '65',
      );
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOne);
      expect(find.text('errorOccurred'), findsOne);
    });

    testWidgets('Shows dialog if clamped', (tester) async {
      final mockUseCase = MockCompleteSetupUseCase();
      final mockNotificationService = MockNotificationService();
      final settingsRepository = MockSettingsRepository();
      when(
        () => settingsRepository.readWakeUpTime(),
      ).thenAnswer((_) async => const TimeOfDay(hour: 8, minute: 0));
      when(
        () => settingsRepository.readSleepTime(),
      ).thenAnswer((_) async => const TimeOfDay(hour: 21, minute: 0));
      when(
        () => settingsRepository.readNotificationFrequency(),
      ).thenAnswer((_) async => 2);
      when(
        () => settingsRepository.saveWakeUpTime(
          const TimeOfDay(hour: 8, minute: 0),
        ),
      ).thenAnswer((_) async {});
      when(
        () => settingsRepository.saveSleepTime(
          const TimeOfDay(hour: 21, minute: 0),
        ),
      ).thenAnswer((_) async {});
      when(
        () => settingsRepository.saveNotificationFrequency(2),
      ).thenAnswer((_) async {});
      when(
        () => mockNotificationService.askForPermission(),
      ).thenAnswer((_) async {});

      when(() => mockUseCase.execute(any(), any())).thenAnswer(
        (_) async => Person(
          age: Age(18),
          weight: Weight.kg(150),
        ).calculateHydrationGoalMl(),
      );

      final container = ProviderContainer(
        overrides: [
          completeSetupUseCaseProvider.overrideWithValue(mockUseCase),
          localNotificationServiceProvider.overrideWithValue(
            mockNotificationService,
          ),
          settingsRepositoryProvider.overrideWithValue(settingsRepository),
          translationProviderProvider.overrideWithValue(
            FakeTranslationProvider(),
          ),
          healthConnectServiceProvider.overrideWithValue(FakeHealthService()),
        ],
      );
      await loadScreen(tester, container);

      await container
          .read(setupViewModelProvider.notifier)
          .completeSetup('18', '150');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(AlertDialog), findsOne);
      expect(find.text('dailyGoalDisclaimerTitle'), findsOne);
    });

    testWidgets(
      'Shows battery prompt after notification permission completes',
      (tester) async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});
        await EasyLocalization.ensureInitialized();
        SharedPreferencesAsyncPlatform.instance =
            InMemorySharedPreferencesAsync.empty();
        final permissionRequest = Completer<void>();
        final mockNotificationService = MockNotificationService();
        when(
          () => mockNotificationService.askForPermission(),
        ).thenAnswer((_) => permissionRequest.future);

        await loadScreen(
          tester,
          ProviderContainer(
            overrides: [
              localNotificationServiceProvider.overrideWithValue(
                mockNotificationService,
              ),
              batteryOptimizationServiceProvider.overrideWithValue(
                FakeBatteryOptimizationService(),
              ),
            ],
          ),
          localized: true,
        );

        await tester.enterText(
          find.widgetWithText(NumberInputFormField, 'Age'),
          '18',
        );
        await tester.enterText(
          find.widgetWithText(NumberInputFormField, 'Weight'),
          '65',
        );
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();

        expect(find.text('Notifications'), findsOne);
        expect(find.text('Want to keep your reminders on time?'), findsNothing);

        await tester.tap(find.text('Ok'));
        await tester.pump();
        expect(find.text('Want to keep your reminders on time?'), findsNothing);
        expect(find.text('Notifications'), findsOne);

        permissionRequest.complete();
        await tester.pumpAndSettle();

        expect(find.text('Want to keep your reminders on time?'), findsOne);
        await tester.tap(find.text('No'));
        await tester.pumpAndSettle();
      },
    );
  });
}
