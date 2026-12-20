import 'package:material_ui/material_ui.dart';
import 'package:hidroly/core/domain/value_objects/cup_value.dart';
import 'package:hidroly/core/domain/enums/unit_systems.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidroly/features/hydration/domain/entities/cup.dart';
import 'package:hidroly/features/hydration/domain/repositories/cup_repository.dart';
import 'package:hidroly/infra/notifications/local_notification_service.dart';
import 'package:mocktail/mocktail.dart';

class MockCupRepository extends Mock implements CupRepository {}

void main() {
  late LocalNotificationService service;

  setUpAll(() {
    service = LocalNotificationService(MockCupRepository());
  });

  group('Notification cup action tests', () {
    test('shows only the custom action when no saved cups exist', () {
      final actions = notificationActionButtonsForCups([], UnitSystem.metric);

      expect(actions.map((action) => action.key), ['water_custom']);
      expect(actions.single.requireInputText, isTrue);
    });

    test('shows up to two ranked cups and retains the custom action', () {
      final cups = [
        Cup(id: 3, amount: CupValue.ml(400), createdAt: DateTime(2026, 1, 1)),
        Cup(id: 5, amount: CupValue.ml(250), createdAt: DateTime(2026, 1, 2)),
        Cup(id: 8, amount: CupValue.ml(300), createdAt: DateTime(2026, 1, 3)),
      ];

      final actions = notificationActionButtonsForCups(cups, UnitSystem.metric);

      expect(actions.map((action) => action.key), [
        'water_cup_3_400',
        'water_cup_5_250',
        'water_custom',
      ]);
      expect(actions.first.label, '400 ml');
      expect(actions.last.requireInputText, isTrue);
      expect(notificationCupActionFromKey(actions.first.key!), (
        id: 3,
        amount: 400,
      ));
    });

    test('shows only available cups before the custom action', () {
      final actions = notificationActionButtonsForCups([
        Cup(id: 2, amount: CupValue.ml(300), createdAt: DateTime(2026, 1, 1)),
      ], UnitSystem.imperial);

      expect(actions.map((action) => action.key), [
        'water_cup_2_300',
        'water_custom',
      ]);
      expect(actions.first.label, '10 oz');
    });

    test('rejects malformed or invalid cup action keys', () {
      expect(notificationCupActionFromKey('water_cup_0_300'), isNull);
      expect(notificationCupActionFromKey('water_cup_1_0'), isNull);
      expect(notificationCupActionFromKey('water_cup_invalid'), isNull);
      expect(notificationCupActionFromKey('water_cup_1_300_extra'), isNull);
    });
  });

  group('Notification water input tests', () {
    test('parses metric milliliters', () {
      expect(waterAmountFromNotificationInput('250', UnitSystem.metric), 250);
    });

    test('accepts a decimal comma for metric amounts', () {
      expect(waterAmountFromNotificationInput('250,5', UnitSystem.metric), 251);
    });

    test('converts imperial ounces to milliliters', () {
      expect(waterAmountFromNotificationInput('8', UnitSystem.imperial), 237);
    });

    test('rejects empty, non-numeric, zero, and negative amounts', () {
      expect(waterAmountFromNotificationInput('', UnitSystem.metric), isNull);
      expect(
        waterAmountFromNotificationInput('water', UnitSystem.metric),
        isNull,
      );
      expect(waterAmountFromNotificationInput('0', UnitSystem.metric), isNull);
      expect(
        waterAmountFromNotificationInput('-10', UnitSystem.metric),
        isNull,
      );
    });
  });

  group('Notification Allow tests', () {
    test('Should allow if is on range', () {
      TimeOfDay now = TimeOfDay(hour: 12, minute: 0);
      TimeOfDay wakeUpTime = TimeOfDay(hour: 8, minute: 0);
      TimeOfDay sleepTime = TimeOfDay(hour: 20, minute: 0);

      final allowed = service.isNotificationAllowed(now, wakeUpTime, sleepTime);
      expect(allowed, isTrue);
    });
    test('Should not allow if is out of range', () {
      TimeOfDay now = TimeOfDay(hour: 6, minute: 0);
      TimeOfDay wakeUpTime = TimeOfDay(hour: 8, minute: 0);
      TimeOfDay sleepTime = TimeOfDay(hour: 20, minute: 0);

      final allowed = service.isNotificationAllowed(now, wakeUpTime, sleepTime);
      expect(allowed, isFalse);
    });
    test('Should work overnight', () {
      TimeOfDay now = TimeOfDay(hour: 0, minute: 0);
      TimeOfDay wakeUpTime = TimeOfDay(hour: 22, minute: 0);
      TimeOfDay sleepTime = TimeOfDay(hour: 04, minute: 0);

      final allowed = service.isNotificationAllowed(now, wakeUpTime, sleepTime);
      expect(allowed, isTrue);
    });
    test('Should work when only minutes are different', () {
      TimeOfDay now = TimeOfDay(hour: 8, minute: 0);
      TimeOfDay wakeUpTime = TimeOfDay(hour: 8, minute: 30);
      TimeOfDay sleepTime = TimeOfDay(hour: 8, minute: 25);

      final allowed = service.isNotificationAllowed(now, wakeUpTime, sleepTime);
      expect(allowed, isTrue);
    });
  });
}
