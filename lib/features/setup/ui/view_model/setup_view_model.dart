import 'package:hidroly/core/providers/local_notification_service_provider.dart';
import 'package:hidroly/core/ui/view_model/hydration_form_view_model.dart';
import 'package:hidroly/core/ui/view_model/notification_settings_card_view_model.dart';
import 'package:hidroly/features/setup/domain/usecases/complete_setup_use_case.dart';
import 'package:hidroly/features/setup/ui/state/setup_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'setup_view_model.g.dart';

@riverpod
class SetupViewModel extends _$SetupViewModel {
  @override
  SetupState build() => SetupState.profile();

  void goToNotificationsStage() {
    state = SetupState.notifications();
  }

  void goToHealthConnectStage() {
    state = SetupState.healthConnect();
  }

  Future<void> completeSetup(String ageText, String weightText) async {
    try {
      final person = ref
          .read(hydrationFormViewModelProvider.notifier)
          .mapToPerson(ageText, weightText);

      final unitSystem = ref.read(hydrationFormViewModelProvider).unit.first;

      state = SetupState.processing();

      final setupResult = await ref
          .read(completeSetupUseCaseProvider)
          .execute(person, unitSystem);

      await ref.read(notificationSettingsCardViewModelProvider.future);
      await ref
          .read(notificationSettingsCardViewModelProvider.notifier)
          .saveSettings();

      state = SetupState.done(dailyGoalClamped: setupResult.isClamped);
    } on Exception catch (e) {
      state = SetupState.error(e.toString());
    }
  }

  Future<void> requestNotificationPermission() async {
    await ref.read(localNotificationServiceProvider).askForPermission();
  }
}
