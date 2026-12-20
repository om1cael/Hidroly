import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidroly/core/data/repositories/settings_repository_impl.dart';
import 'package:hidroly/core/ui/helpers/battery_settings_prompt.dart';
import 'package:hidroly/infra/battery/battery_optimization_service.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class FakeBatteryOptimizationService implements BatteryOptimizationService {
  @override
  bool isSupported = true;

  bool unrestricted = false;
  int openSettingsCalls = 0;

  @override
  Future<bool> isUnrestricted() async => unrestricted;

  @override
  Future<void> openBatterySettings() async {
    openSettingsCalls++;
  }
}

class BatteryPromptTestHost extends ConsumerWidget {
  const BatteryPromptTestHost({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: TextButton(
        onPressed: () => maybeShowBatterySettingsPrompt(context, ref),
        child: const Text('show prompt'),
      ),
    );
  }
}

void main() {
  late ProviderContainer container;
  late FakeBatteryOptimizationService batteryService;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    batteryService = FakeBatteryOptimizationService();
    container = ProviderContainer.test(
      overrides: [
        batteryOptimizationServiceProvider.overrideWithValue(batteryService),
      ],
    );
  });

  Future<void> loadScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: BatteryPromptTestHost()),
      ),
    );
  }

  testWidgets('No dismisses and permanently suppresses the prompt', (
    tester,
  ) async {
    await loadScreen(tester);

    await tester.tap(find.text('show prompt'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOne);

    await tester.tap(find.text('no'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('show prompt'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(
      await container
          .read(settingsRepositoryProvider)
          .readBatterySettingsPromptShown(),
      isTrue,
    );
  });

  testWidgets('Ok opens battery settings and the prompt does not return', (
    tester,
  ) async {
    await loadScreen(tester);

    await tester.tap(find.text('show prompt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ok'));
    await tester.pumpAndSettle();

    expect(batteryService.openSettingsCalls, 1);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.tap(find.text('show prompt'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Does not prompt when battery use is already unrestricted', (
    tester,
  ) async {
    batteryService.unrestricted = true;
    await loadScreen(tester);

    await tester.tap(find.text('show prompt'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(
      await container
          .read(settingsRepositoryProvider)
          .readBatterySettingsPromptShown(),
      isFalse,
    );
  });
}
