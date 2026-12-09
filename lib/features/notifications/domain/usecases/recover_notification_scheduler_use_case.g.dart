// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recover_notification_scheduler_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(recoverNotificationSchedulerUseCase)
final recoverNotificationSchedulerUseCaseProvider =
    RecoverNotificationSchedulerUseCaseProvider._();

final class RecoverNotificationSchedulerUseCaseProvider
    extends
        $FunctionalProvider<
          RecoverNotificationSchedulerUseCase,
          RecoverNotificationSchedulerUseCase,
          RecoverNotificationSchedulerUseCase
        >
    with $Provider<RecoverNotificationSchedulerUseCase> {
  RecoverNotificationSchedulerUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recoverNotificationSchedulerUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$recoverNotificationSchedulerUseCaseHash();

  @$internal
  @override
  $ProviderElement<RecoverNotificationSchedulerUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecoverNotificationSchedulerUseCase create(Ref ref) {
    return recoverNotificationSchedulerUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecoverNotificationSchedulerUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecoverNotificationSchedulerUseCase>(
        value,
      ),
    );
  }
}

String _$recoverNotificationSchedulerUseCaseHash() =>
    r'989671590997e72733e9a30da24327024d8428e7';
