// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'personal_goal_sheet_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PersonalGoalSheetViewModel)
final personalGoalSheetViewModelProvider =
    PersonalGoalSheetViewModelProvider._();

final class PersonalGoalSheetViewModelProvider
    extends
        $AsyncNotifierProvider<
          PersonalGoalSheetViewModel,
          PersonalGoalSheetState
        > {
  PersonalGoalSheetViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'personalGoalSheetViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$personalGoalSheetViewModelHash();

  @$internal
  @override
  PersonalGoalSheetViewModel create() => PersonalGoalSheetViewModel();
}

String _$personalGoalSheetViewModelHash() =>
    r'9a3e7d4b9633225ea8ef7c0607c154d9be5e6446';

abstract class _$PersonalGoalSheetViewModel
    extends $AsyncNotifier<PersonalGoalSheetState> {
  FutureOr<PersonalGoalSheetState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<PersonalGoalSheetState>, PersonalGoalSheetState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<PersonalGoalSheetState>,
                PersonalGoalSheetState
              >,
              AsyncValue<PersonalGoalSheetState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
