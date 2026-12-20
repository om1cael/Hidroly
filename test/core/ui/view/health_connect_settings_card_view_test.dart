import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidroly/core/domain/enums/health_connect_availability.dart';
import 'package:hidroly/core/ui/view/health_connect_settings_card_view.dart';
import 'package:hidroly/core/ui/view_model/health_connect_settings_card_view_model.dart';
import 'package:hidroly/infra/health_connect/health_connect_service.dart';

import '../../../../testing/fake_health_service.dart';

void main() {
  Future<ProviderContainer> pumpCard(
    WidgetTester tester,
    FakeHealthService service,
  ) async {
    final container = ProviderContainer(
      overrides: [healthConnectServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(body: HealthConnectSettingsCardView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('offers installation when Health Connect is unavailable', (
    tester,
  ) async {
    final service = FakeHealthService()
      ..availability = HealthConnectAvailability.unavailable;

    await pumpCard(tester, service);

    expect(find.text('installHealthConnect'), findsOne);
    expect(find.text('healthConnectInstallRequired'), findsOne);
    await tester.tap(find.text('install'));
    await tester.pumpAndSettle();

    expect(service.installCalls, 1);
    expect(find.byType(Switch), findsNothing);
  });

  testWidgets('shows the sync switch only when Health Connect is available', (
    tester,
  ) async {
    await pumpCard(tester, FakeHealthService());

    expect(find.byType(Switch), findsOne);
  });

  testWidgets('shows disable notice only after a user turns sync off', (
    tester,
  ) async {
    await pumpCard(tester, FakeHealthService());

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.text('healthConnectDisable'), findsOne);
  });

  testWidgets('does not show disable notice when availability changes', (
    tester,
  ) async {
    final service = FakeHealthService();
    final container = await pumpCard(tester, service);

    service.availability = HealthConnectAvailability.unavailable;
    container.invalidate(healthConnectSettingsCardViewModelProvider);
    await tester.pumpAndSettle();

    expect(find.text('installHealthConnect'), findsOne);
    expect(find.text('healthConnectDisable'), findsNothing);
  });

  testWidgets('offers installation when the provider needs an update', (
    tester,
  ) async {
    final service = FakeHealthService()
      ..availability = HealthConnectAvailability.updateRequired;

    await pumpCard(tester, service);

    expect(find.text('installHealthConnect'), findsOne);
    expect(find.text('healthConnectInstallRequired'), findsOne);
    await tester.tap(find.text('install'));
    await tester.pumpAndSettle();

    expect(service.installCalls, 1);
    expect(find.byType(Switch), findsNothing);
  });
}
