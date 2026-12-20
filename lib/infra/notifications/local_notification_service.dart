import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hidroly/core/data/repositories/day_repository_impl.dart';
import 'package:hidroly/core/data/repositories/settings_repository_impl.dart';
import 'package:hidroly/core/domain/enums/unit_systems.dart';
import 'package:hidroly/core/domain/interfaces/notification_service.dart';
import 'package:hidroly/core/logging/app_logger.dart';
import 'package:hidroly/core/domain/value_objects/cup_value.dart';
import 'package:hidroly/core/domain/value_objects/water.dart';
import 'package:hidroly/core/providers/local_notification_service_provider.dart';
import 'package:hidroly/features/hydration/data/repositories/cup_repository_impl.dart';
import 'package:hidroly/features/hydration/domain/entities/cup.dart';
import 'package:hidroly/features/hydration/domain/repositories/cup_repository.dart';
import 'package:hidroly/features/hydration/data/repositories/hydration_repository_impl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:workmanager/workmanager.dart';

/// Parses the amount entered in a notification and converts it to milliliters.
/// Imperial input is interpreted as fluid ounces; metric input as milliliters.
int? waterAmountFromNotificationInput(String input, UnitSystem unitSystem) {
  final amount = double.tryParse(input.trim().replaceAll(',', '.'));

  final minAmount = CupValue.minValueFor(unitSystem);
  final maxAmount = CupValue.maxValueFor(unitSystem);

  if (amount == null ||
      !amount.isFinite ||
      amount < minAmount ||
      amount > maxAmount) {
    return null;
  }

  return unitSystem == UnitSystem.metric
      ? Water.ml(amount.round()).ml
      : Water.fromOz(amount.round()).ml;
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != 'send_notification') return Future.value(true);
    final providerContainer = ProviderContainer();

    try {
      final title = inputData!['title'];
      final body = inputData['body'];

      final dayRepository = providerContainer.read(dayRepositoryProvider);
      final notificationService = providerContainer.read(
        localNotificationServiceProvider,
      );
      final settingsRepository = providerContainer.read(
        settingsRepositoryProvider,
      );

      final now = TimeOfDay.now();
      final wakeUpTime = await settingsRepository.readWakeUpTime();
      final sleepTime = await settingsRepository.readSleepTime();
      final unitSystem = await settingsRepository.readUnitSystem();

      final latestDay = await dayRepository.readOrCreateByDate(DateTime.now());
      if (latestDay.currentAmount.ml >= latestDay.dailyGoal.ml) {
        return true;
      }

      await notificationService.initialize();

      final isNotificationAllowed = notificationService.isNotificationAllowed(
        now,
        wakeUpTime,
        sleepTime,
      );

      if (isNotificationAllowed) {
        await notificationService.showNotification(title, body, unitSystem);
      }

      return true;
    } catch (error, stackTrace) {
      appLogger.e(
        'Sending scheduled notification failed (${error.runtimeType})',
        stackTrace: stackTrace,
      );
      rethrow;
    } finally {
      providerContainer.dispose();
    }
  });
}

@pragma('vm:entry-point')
Future<void> onActionReceivedMethod(ReceivedAction receivedAction) async {
  final providerContainer = ProviderContainer();

  try {
    final cupMap = {'water_standard': 200, 'water_medium': 300};
    final buttonKey = receivedAction.buttonKeyPressed;
    int? waterAmount = cupMap[buttonKey];
    int? cupId;

    final cupAction = notificationCupActionFromKey(buttonKey);
    if (cupAction != null) {
      waterAmount = cupAction.amount;
      final cup = await providerContainer
          .read(cupRepositoryProvider)
          .read(cupAction.id);
      if (cup?.amount.value == cupAction.amount) {
        cupId = cupAction.id;
      }
    }

    if (buttonKey == 'water_custom') {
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
          .addWater(latestDay.id, waterAmount, cupId: cupId);
    }
  } catch (error, stackTrace) {
    appLogger.e(
      'Processing notification action failed (${error.runtimeType})',
      stackTrace: stackTrace,
    );
    rethrow;
  } finally {
    providerContainer.dispose();
  }
}

class LocalNotificationService implements NotificationService {
  final CupRepository _cupRepository;

  const LocalNotificationService(this._cupRepository);

  @override
  Future<void> initialize() async {
    await AwesomeNotifications()
        .initialize('resource://drawable/ic_notification', [
          NotificationChannel(
            channelKey: 'reminders',
            channelName: 'Reminders',
            channelDescription: 'Receive reminders to drink water',
            importance: NotificationImportance.High,
          ),
        ]);

    AwesomeNotifications().setListeners(
      onActionReceivedMethod: onActionReceivedMethod,
    );
  }

  @override
  Future<void> showNotification(
    String title,
    String body,
    UnitSystem unitSystem,
  ) async {
    final cups = await _cupRepository.readMostUsed(limit: 2);
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 0,
        channelKey: 'reminders',
        title: title,
        body: body,
      ),
      actionButtons: notificationActionButtonsForCups(cups, unitSystem),
    );
  }

  @override
  Future<void> setUpScheduler(String title, String body, int frequency) async {
    await Workmanager().registerPeriodicTask(
      'notification',
      'send_notification',
      existingWorkPolicy: .replace,
      frequency: Duration(hours: frequency),
      inputData: {'title': title, 'body': body},
    );
  }

  @override
  Future<void> askForPermission() async {
    await AwesomeNotifications().requestPermissionToSendNotifications();
  }

  @override
  bool isNotificationAllowed(
    TimeOfDay now,
    TimeOfDay wakeUpTime,
    TimeOfDay sleepTime,
  ) {
    bool isNotificationAllowed =
        (now.isAtSameTimeAs(wakeUpTime) || now.isAfter(wakeUpTime)) &&
        now.isBefore(sleepTime);

    if (sleepTime.hour < wakeUpTime.hour ||
        (sleepTime.hour == wakeUpTime.hour) &&
            (sleepTime.minute < wakeUpTime.minute)) {
      isNotificationAllowed =
          now.isAfter(wakeUpTime) || now.isBefore(sleepTime);
    }

    return isNotificationAllowed;
  }
}

List<NotificationActionButton> notificationActionButtonsForCups(
  List<Cup> cups,
  UnitSystem unitSystem,
) => [
  for (final cup in cups.take(2))
    NotificationActionButton(
      key: 'water_cup_${cup.id}_${cup.amount.value}',
      label:
          '${cup.amount.toWater().valueIn(unitSystem)} '
          '${unitSystem == UnitSystem.metric ? 'ml' : 'oz'}',
      actionType: .SilentBackgroundAction,
    ),
  NotificationActionButton(
    key: 'water_custom',
    label: 'Custom',
    requireInputText: true,
    actionType: .SilentAction,
  ),
];

({int id, int amount})? notificationCupActionFromKey(String key) {
  final parts = key.split('_');
  if (parts.length != 4 || parts[0] != 'water' || parts[1] != 'cup') {
    return null;
  }

  final id = int.tryParse(parts[2]);
  final amount = int.tryParse(parts[3]);
  if (id == null || amount == null || id <= 0 || amount <= 0) {
    return null;
  }

  return (id: id, amount: amount);
}
