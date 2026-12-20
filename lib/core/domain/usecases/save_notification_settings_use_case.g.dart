// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_notification_settings_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(saveNotificationSettingsUseCase)
final saveNotificationSettingsUseCaseProvider =
    SaveNotificationSettingsUseCaseProvider._();

final class SaveNotificationSettingsUseCaseProvider
    extends
        $FunctionalProvider<
          SaveNotificationSettingsUseCase,
          SaveNotificationSettingsUseCase,
          SaveNotificationSettingsUseCase
        >
    with $Provider<SaveNotificationSettingsUseCase> {
  SaveNotificationSettingsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveNotificationSettingsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$saveNotificationSettingsUseCaseHash();

  @$internal
  @override
  $ProviderElement<SaveNotificationSettingsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SaveNotificationSettingsUseCase create(Ref ref) {
    return saveNotificationSettingsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SaveNotificationSettingsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SaveNotificationSettingsUseCase>(
        value,
      ),
    );
  }
}

String _$saveNotificationSettingsUseCaseHash() =>
    r'2184c08415bbd7207a10fe43469011b61389e2bf';
