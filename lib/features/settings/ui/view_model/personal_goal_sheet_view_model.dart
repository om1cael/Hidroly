import 'package:hidroly/core/data/repositories/day_repository_impl.dart';
import 'package:hidroly/core/domain/enums/unit_systems.dart';
import 'package:hidroly/core/domain/hydration_constraints.dart';
import 'package:hidroly/core/domain/value_objects/goal.dart';
import 'package:hidroly/core/domain/value_objects/water.dart';
import 'package:hidroly/core/providers/unit_system_provider.dart';
import 'package:hidroly/core/ui/enums/input_status.dart';
import 'package:hidroly/features/hydration/ui/view_model/hydration_view_model.dart';
import 'package:hidroly/features/settings/ui/state/personal_goal_sheet_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'personal_goal_sheet_view_model.g.dart';

@riverpod
class PersonalGoalSheetViewModel extends _$PersonalGoalSheetViewModel {
  @override
  Future<PersonalGoalSheetState> build() async {
    final unitSystem = await ref.watch(unitSystemProviderProvider.future);
    final currentDay = await ref.read(dayRepositoryProvider).readLatest();
    final currentGoal = Goal.ml(currentDay.dailyGoal.ml).valueIn(unitSystem);

    return PersonalGoalSheetState(
      unitSystem: unitSystem,
      currentGoal: currentGoal,
    );
  }

  Future<void> save(int value) async {
    final dayRepository = ref.read(dayRepositoryProvider);

    final currentDay = await dayRepository.readLatest();
    final goal = _getGoalValue(value);

    if (goal.ml > HydrationConstraints.maxWaterSuggestionMl) {
      state = AsyncValue.data(
        state.requireValue.copyWith(goalOutsideBoundaries: true),
      );
    }

    final updatedDay = currentDay.copyWith(dailyGoal: Water.ml(goal.ml));

    ref.invalidate(hydrationViewModelProvider);
    await dayRepository.update(updatedDay);
    state = AsyncValue.data(state.requireValue.copyWith(currentGoal: value));
  }

  InputStatus validateGoal(String? content) {
    if (content == null || content.isEmpty) {
      return .noInput;
    }

    try {
      int value = int.tryParse(content) ?? 0;
      _getGoalValue(value);
    } catch (_) {
      return .outOfBoundaries;
    }

    return .success;
  }

  Goal _getGoalValue(int value) {
    return state.requireValue.unitSystem == UnitSystem.metric
        ? Goal.ml(value)
        : Goal.fromOz(value);
  }
}
