import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidroly/core/domain/enums/health_connect_availability.dart';
import 'package:hidroly/core/domain/enums/unit_systems.dart';
import 'package:hidroly/features/settings/ui/state/personal_goal_sheet_state.dart';
import 'package:hidroly/features/settings/ui/view/components/you_section.dart';
import 'package:hidroly/features/settings/ui/view_model/personal_goal_sheet_view_model.dart';
import 'package:hidroly/infra/health_connect/health_connect_service.dart';

import '../../../../../../testing/fake_health_service.dart';

class ReadyPersonalGoalViewModel extends PersonalGoalSheetViewModel {
  @override
  Future<PersonalGoalSheetState> build() async =>
      PersonalGoalSheetState(unitSystem: UnitSystem.metric, currentGoal: 2000);
}

void main() {
  Future<void> pumpSection(
    WidgetTester tester,
    FakeHealthService service,
  ) async {
    final container = ProviderContainer(
      overrides: [
        healthConnectServiceProvider.overrideWithValue(service),
        personalGoalSheetViewModelProvider.overrideWith(
          ReadyPersonalGoalViewModel.new,
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: SettingsYouSection())),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows Health Connect settings when unavailable', (tester) async {
    final service = FakeHealthService()
      ..availability = HealthConnectAvailability.unavailable;

    await pumpSection(tester, service);

    expect(find.text('healthConnect'), findsOne);
  });

  testWidgets('shows Health Connect settings when an install is offered', (
    tester,
  ) async {
    final service = FakeHealthService()
      ..availability = HealthConnectAvailability.updateRequired;

    await pumpSection(tester, service);

    expect(find.text('healthConnect'), findsOne);
  });
}
