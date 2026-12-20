import 'package:freezed_annotation/freezed_annotation.dart';

part 'hydration_goal.freezed.dart';

@freezed
class HydrationGoal with _$HydrationGoal {
  const HydrationGoal({
    required this.rawDailyGoal,
    required this.clampedGoal,
  });

  final int rawDailyGoal;
  final int clampedGoal;

  bool get isClamped => rawDailyGoal != clampedGoal;
}