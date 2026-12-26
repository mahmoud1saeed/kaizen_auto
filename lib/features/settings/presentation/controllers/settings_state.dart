import 'package:kaizen_auto/features/settings/domain/entities/shop_settings.dart';

/// Immutable UI state for [SettingsCubit].
class SettingsState {
  const SettingsState({
    this.shopSettings = const ShopSettings(),
    this.isSaving = false,
    this.saveSuccessTick = 0,
    this.errorMessage,
  });

  final ShopSettings shopSettings;
  final bool isSaving;
  final int saveSuccessTick;
  final String? errorMessage;

  SettingsState copyWith({
    ShopSettings? shopSettings,
    bool? isSaving,
    int? saveSuccessTick,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) => SettingsState(
    shopSettings: shopSettings ?? this.shopSettings,
    isSaving: isSaving ?? this.isSaving,
    saveSuccessTick: saveSuccessTick ?? this.saveSuccessTick,
    errorMessage: clearErrorMessage
        ? null
        : (errorMessage ?? this.errorMessage),
  );
}
