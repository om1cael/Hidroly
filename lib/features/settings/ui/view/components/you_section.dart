import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hidroly/core/domain/enums/health_connect_availability.dart';
import 'package:hidroly/core/ui/extensions/unit_system_ui_extension.dart';
import 'package:hidroly/core/ui/view_model/health_connect_settings_card_view_model.dart';
import 'package:hidroly/features/settings/ui/view/components/personal_goal_sheet.dart';
import 'package:hidroly/features/settings/ui/view_model/personal_goal_sheet_view_model.dart';

class SettingsYouSection extends ConsumerWidget {
  const SettingsYouSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personalGoalState = ref.watch(personalGoalSheetViewModelProvider);
    final healthConnectState = ref.watch(
      healthConnectSettingsCardViewModelProvider,
    );
    final showHealthConnect =
        healthConnectState.hasValue &&
        healthConnectState.requireValue.availability !=
            HealthConnectAvailability.unavailable;

    return Card(
      child: Column(
        children: [
          ListTile(
            title: Text('personalGoal'.tr()),
            subtitle: personalGoalState.when(
              data: (data) =>
                  Text('${data.currentGoal} ${data.unitSystem.unitLabel}'),
              error: (_, _) => Text('errorOccurred'.tr()),
              loading: () => const SizedBox.shrink(),
            ),
            leading: CircleAvatar(child: Icon(Icons.person)),
            onTap: () async {
              return showModalBottomSheet(
                isScrollControlled: true,
                context: context,
                builder: (_) {
                  return PersonalGoalSheet();
                },
              );
            },
          ),
          ListTile(
            title: Text('notifications'.tr()),
            subtitle: Text('notificationsAdjust'.tr()),
            leading: CircleAvatar(child: Icon(Icons.notifications)),
            trailing: Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/notifications'),
          ),
          if (showHealthConnect)
            ListTile(
              title: Text('healthConnect'.tr()),
              subtitle: Text('healthConnectShortDescription'.tr()),
              leading: CircleAvatar(child: Icon(Icons.monitor_heart)),
              trailing: Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/health-connect'),
            ),
        ],
      ),
    );
  }
}
