import 'package:hidroly/core/providers/local_notification_service_provider.dart';
import 'package:hidroly/core/domain/enums/health_connect_availability.dart';
import 'package:hidroly/core/ui/view_model/hydration_form_view_model.dart';
import 'package:hidroly/features/setup/domain/usecases/complete_setup_use_case.dart';
import 'package:hidroly/features/setup/ui/state/setup_state.dart';
import 'package:hidroly/infra/health_connect/health_connect_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'setup_view_model.g.dart';

@riverpod
class SetupViewModel extends _$SetupViewModel {
  @override
  SetupState build() => SetupState.profile();

  void goToNotificationsStage() {
    state = SetupState.notifications();
  }

  Future<void> goToHealthConnectStage(String ageText, String weightText) async {
    if (!state.maybeWhen(notifications: () => true, orElse: () => false)) {
      return;
    }

    state = SetupState.processing();

    try {
      final availability = await ref
          .read(healthConnectServiceProvider)
          .getAvailability();

      if (availability == HealthConnectAvailability.unavailable) {
        await completeSetup(ageText, weightText);
        return;
      }

      state = SetupState.healthConnect();
    } on Exception catch (e) {
      state = SetupState.error(e.toString());
    }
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

      state = SetupState.done(dailyGoalClamped: setupResult.isClamped);
    } on Exception catch (e) {
      state = SetupState.error(e.toString());
    }
  }

  Future<void> requestNotificationPermission() async {
    await ref.read(localNotificationServiceProvider).askForPermission();
  }
}
