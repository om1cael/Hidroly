import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidroly/core/data/repositories/day_repository_impl.dart';
import 'package:hidroly/core/data/repositories/settings_repository_impl.dart';
import 'package:hidroly/core/domain/entities/day.dart';
import 'package:hidroly/core/domain/enums/unit_systems.dart';
import 'package:hidroly/core/domain/repositories/day_repository.dart';
import 'package:hidroly/core/domain/repositories/settings_repository.dart';
import 'package:hidroly/core/domain/value_objects/water.dart';
import 'package:hidroly/core/providers/unit_system_provider.dart';
import 'package:hidroly/core/ui/components/number_input_form_field.dart';
import 'package:hidroly/features/settings/ui/view/components/personal_goal_sheet.dart';
import 'package:hidroly/features/settings/ui/view/components/you_section.dart';
import 'package:hidroly/features/settings/ui/view_model/personal_goal_sheet_view_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockDayRepository extends Mock implements DayRepository {}

class _MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  const locale = Locale('en', 'US');

  setUpAll(() {
    registerFallbackValue(UnitSystem.metric);
  });

  testWidgets('shows the current goal in the selected unit', (tester) async {
    final dayRepository = _MockDayRepository();
    final settingsRepository = _MockSettingsRepository();

    when(() => dayRepository.readLatest()).thenAnswer(
      (_) async =>
          Day(dailyGoal: Water.ml(2500), createdAt: DateTime(2026, 1, 1)),
    );
    when(
      () => settingsRepository.readUnitSystem(),
    ).thenAnswer((_) async => UnitSystem.metric);
    when(
      () => settingsRepository.saveUnitSystem(any()),
    ).thenAnswer((_) async {});

    final container = ProviderContainer(
      overrides: [
        dayRepositoryProvider.overrideWithValue(dayRepository),
        settingsRepositoryProvider.overrideWithValue(settingsRepository),
      ],
    );
    await container.read(personalGoalSheetViewModelProvider.future);
    addTearDown(container.dispose);

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [locale],
        path: 'assets/translations',
        fallbackLocale: locale,
        startLocale: locale,
        child: UncontrolledProviderScope(
          container: container,
          child: Builder(
            builder: (context) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: const Scaffold(body: SettingsYouSection()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2500 ml'), findsOneWidget);
    await tester.tap(find.text('Personal Goal'));
    await tester.pumpAndSettle();

    final input = tester.widget<TextFormField>(find.byType(TextFormField));
    final numberInput = tester.widget<NumberInputFormField>(
      find.byType(NumberInputFormField),
    );
    expect(input.controller?.text, '2500');
    expect(numberInput.autoFocus, isTrue);
    expect(
      find.text('This goal will be used for every day from now on.'),
      findsOneWidget,
    );
    expect(find.textContaining('Current daily goal'), findsNothing);
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText))
          .focusNode
          .hasPrimaryFocus,
      isTrue,
    );

    Navigator.of(tester.element(find.byType(PersonalGoalSheet))).pop();
    await tester.pumpAndSettle();

    container
        .read(unitSystemProviderProvider.notifier)
        .setUnitSystem(UnitSystem.imperial);
    await tester.pumpAndSettle();

    expect(find.text('85 oz'), findsOneWidget);
    await tester.tap(find.text('Personal Goal'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller?.text,
      '85',
    );
  });
}
