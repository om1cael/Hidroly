import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hidroly/core/domain/enums/health_connect_availability.dart';
import 'package:hidroly/core/ui/extensions/snack_bar_extension.dart';
import 'package:hidroly/core/ui/view_model/health_connect_settings_card_view_model.dart';

class HealthConnectSettingsCardView extends ConsumerStatefulWidget {
  final bool showExportButton;

  const HealthConnectSettingsCardView({
    super.key,
    this.showExportButton = true,
  });

  @override
  ConsumerState<HealthConnectSettingsCardView> createState() =>
      _HealthConnectSettingsCardViewState();
}

class _HealthConnectSettingsCardViewState
    extends ConsumerState<HealthConnectSettingsCardView>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(healthConnectSettingsCardViewModelProvider);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(healthConnectSettingsCardViewModelProvider);

    ref.listen(healthConnectSettingsCardViewModelProvider, (previous, next) {
      if (previous == null || next.value == null) return;

      if ((previous.hasValue &&
              !previous.requireValue.askForAppSettingsRedirect) &&
          next.requireValue.askForAppSettingsRedirect) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('healthConnectEnableFailTitle'.tr()),
            content: Text('healthConnectEnableFail'.tr()),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('ok'.tr()),
              ),
            ],
          ),
        );
      }
    });

    return state.when(
      error: (_, _) => Text('errorOccurred'.tr()),
      loading: () => Center(child: CircularProgressIndicator()),
      data: (data) {
        if (data.availability != HealthConnectAvailability.available) {
          return Card(
            child: ListTile(
              title: Text('installHealthConnect'.tr()),
              subtitle: Text(
                'healthConnectInstallRequired'.tr(),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              trailing: TextButton(
                onPressed: () async {
                  try {
                    await ref
                        .read(
                          healthConnectSettingsCardViewModelProvider.notifier,
                        )
                        .installHealthConnect();
                  } catch (_) {
                    if (context.mounted) {
                      context.showSnackBar('errorOccurred'.tr());
                    }
                  }
                },
                child: Text('install'.tr()),
              ),
            ),
          );
        }

        return Card(
          child: Column(
            children: [
              ListTile(
                title: Text('enable'.tr()),
                subtitle: Text(
                  data.enabled
                      ? 'healthConnectSyncOn'.tr()
                      : 'healthConnectSyncOff'.tr(),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                leading: CircleAvatar(child: Icon(Icons.power_settings_new)),
                trailing: Switch(
                  value: data.enabled,
                  onChanged: (value) async {
                    final viewModel = ref.read(
                      healthConnectSettingsCardViewModelProvider.notifier,
                    );
                    await viewModel.changeSyncState(value);

                    if (!value && data.enabled && context.mounted) {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text('important'.tr()),
                          content: Text('healthConnectDisable'.tr()),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text('understand'.tr()),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                ),
              ),

              if (widget.showExportButton)
                ListTile(
                  title: Text('healthConnectSendHistory'.tr()),
                  subtitle: data.isExporting
                      ? LinearProgressIndicator()
                      : Text(
                          'healthConnectSendHistoryDescription'.tr(),
                          style: TextStyle(fontSize: 12),
                        ),
                  leading: CircleAvatar(child: Icon(Icons.upload)),
                  onTap: () async {
                    try {
                      await ref
                          .read(
                            healthConnectSettingsCardViewModelProvider.notifier,
                          )
                          .exportEntries();

                      if (!context.mounted) return;
                      context.showSnackBar(
                        'healthConnectExportSuccessful'.tr(),
                      );
                    } catch (_) {
                      context.showSnackBar('errorOccurred'.tr());
                    }
                  },
                  enabled: data.enabled,
                ),
            ],
          ),
        );
      },
    );
  }
}
