import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hidroly/core/data/repositories/settings_repository_impl.dart';
import 'package:hidroly/infra/battery/battery_optimization_service.dart';

Future<void> maybeShowBatterySettingsPrompt(
  BuildContext context,
  WidgetRef ref,
) async {
  final batteryService = ref.read(batteryOptimizationServiceProvider);
  if (!batteryService.isSupported) return;

  final settingsRepository = ref.read(settingsRepositoryProvider);
  if (await settingsRepository.readBatterySettingsPromptShown()) return;
  if (await batteryService.isUnrestricted()) return;

  await settingsRepository.saveBatterySettingsPromptShown(true);
  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('batterySettingsTitle'.tr()),
      content: Text('batterySettingsMessage'.tr()),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text('no'.tr()),
        ),
        FilledButton(
          onPressed: () async {
            await batteryService.openBatterySettings();
            if (dialogContext.mounted) {
              Navigator.of(dialogContext).pop();
            }
          },
          child: Text('ok'.tr()),
        ),
      ],
    ),
  );
}
