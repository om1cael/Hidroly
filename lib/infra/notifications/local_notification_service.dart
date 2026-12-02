import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:hidroly/core/data/repositories/day_repository_impl.dart';
import 'package:hidroly/core/data/repositories/settings_repository_impl.dart';
import 'package:hidroly/core/domain/enums/unit_systems.dart';
import 'package:hidroly/core/domain/interfaces/notification_service.dart';
import 'package:hidroly/core/domain/value_objects/cup_value.dart';
import 'package:hidroly/core/domain/value_objects/water.dart';
import 'package:hidroly/core/providers/local_notification_service_provider.dart';
import 'package:hidroly/features/hydration/data/repositories/hydration_repository_impl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:workmanager/workmanager.dart';

/// Parses the amount entered in a notification and converts it to milliliters.
/// Imperial input is interpreted as fluid ounces; metric input as milliliters.
int? waterAmountFromNotificationInput(String input, UnitSystem unitSystem) {
  final amount = double.tryParse(input.trim().replaceAll(',', '.'));
  
  final minAmount = CupValue.minValueFor(unitSystem);
  final maxAmount = CupValue.maxValueFor(unitSystem);

  if (amount == null || !amount.isFinite || amount < minAmount || amount > maxAmount) return null;

  return unitSystem == UnitSystem.metric
      ? Water.ml(amount.round()).ml
      : Water.fromOz(amount.round()).ml;
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != 'send_notification') return Future.value(true);
    final providerContainer = ProviderContainer();

    final title = inputData!['title'];
    final body = inputData['body'];

    final dayRepository = providerContainer.read(dayRepositoryProvider);
    final notificationService = providerContainer.read(localNotificationServiceProvider);
    final settingsRepository = providerContainer.read(settingsRepositoryProvider);

    final now = TimeOfDay.now();
    final wakeUpTime = await settingsRepository.readWakeUpTime();
    final sleepTime = await settingsRepository.readSleepTime();
    final unitSystem = await settingsRepository.readUnitSystem();

    final latestDay = await dayRepository.readOrCreateByDate(DateTime.now());
    if (latestDay.currentAmount.ml >= latestDay.dailyGoal.ml) {
      return Future.value(true);
    }

    await notificationService.initialize();

    bool isNotificationAllowed = notificationService.isNotificationAllowed(
      now,
      wakeUpTime,
      sleepTime,
    );

    if (isNotificationAllowed) {
      notificationService.showNotification(title, body, unitSystem);
    }

    providerContainer.dispose();
    return Future.value(true);
  });
}

@pragma('vm:entry-point')
Future<void> onActionReceivedMethod(ReceivedAction receivedAction) async {
  final providerContainer = ProviderContainer();

  try {
    final cupMap = {
      'water_standard': 200,
      'water_medium': 300,
      'water_bottle': 500,
    };
    int? waterAmount = cupMap[receivedAction.buttonKeyPressed];

    if (receivedAction.buttonKeyPressed == 'water_custom') {
      final unitSystem = await providerContainer
          .read(settingsRepositoryProvider)
          .readUnitSystem();
      waterAmount = waterAmountFromNotificationInput(
        receivedAction.buttonKeyInput,
        unitSystem,
      );
    }

    if (waterAmount != null) {
      final latestDay = await providerContainer
          .read(dayRepositoryProvider)
          .readOrCreateByDate(DateTime.now());

      await providerContainer
          .read(hydrationRepositoryProvider)
          .addWater(latestDay.id, waterAmount);
    }
  } finally {
    providerContainer.dispose();
  }
}

class LocalNotificationService implements NotificationService {
  @override
  Future<void> initialize() async {
    await AwesomeNotifications().initialize(
      'resource://drawable/ic_notification',
      [
          NotificationChannel(
            channelKey: 'reminders',
            channelName: 'Reminders',
            channelDescription: 'Receive reminders to drink water',
            importance: NotificationImportance.High,
        )
      ],
    );

    AwesomeNotifications().setListeners(
      onActionReceivedMethod: onActionReceivedMethod,
    );
  }

  @override
  Future<void> showNotification(
    String title,
    String body,
    UnitSystem unitSystem
  ) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 0,
        channelKey: 'reminders',
        title: title,
        body: body,
      ),
      actionButtons: <NotificationActionButton>[
        NotificationActionButton(
          key: 'water_standard',
          label: unitSystem == .metric ? '200 ml' : '7 oz',
          actionType: .SilentBackgroundAction,
        ),
        NotificationActionButton(
          key: 'water_medium',
          label: unitSystem == .metric ? '300 ml' : '10 oz',
          actionType: .SilentBackgroundAction,
        ),
        NotificationActionButton(
          key: 'water_bottle',
          label: unitSystem == .metric ? '500 ml' : '17 oz',
          actionType: .SilentBackgroundAction,
        ),
        NotificationActionButton(
          key: 'water_custom',
          label: 'Custom',
          requireInputText: true,
          actionType: .SilentAction,
        ),
      ],
    );
  }

  @override
  void setUpScheduler(String title, String body, int frequency) {
    Workmanager().registerPeriodicTask(
      'notification',
      'send_notification',
      existingWorkPolicy: .replace,
      frequency: Duration(hours: frequency),
      inputData: {
        'title': title,
        'body': body,
      }
    );
  }

  @override
  Future<void> askForPermission() async {
    await AwesomeNotifications().requestPermissionToSendNotifications();
  }

  @override
  bool isNotificationAllowed(TimeOfDay now, TimeOfDay wakeUpTime, TimeOfDay sleepTime) {
    bool isNotificationAllowed =
      (now.isAtSameTimeAs(wakeUpTime) || now.isAfter(wakeUpTime)) && now.isBefore(sleepTime);

    if(sleepTime.hour < wakeUpTime.hour || (sleepTime.hour == wakeUpTime.hour) && (sleepTime.minute < wakeUpTime.minute)) {
      isNotificationAllowed = now.isAfter(wakeUpTime) || now.isBefore(sleepTime);
    }

    return isNotificationAllowed;
  }
}
