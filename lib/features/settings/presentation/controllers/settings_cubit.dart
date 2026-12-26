import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kaizen_auto/features/settings/domain/entities/shop_settings.dart';
import 'package:kaizen_auto/features/settings/domain/usecases/get_shop_settings_usecase.dart';
import 'package:kaizen_auto/features/settings/domain/usecases/save_shop_settings_usecase.dart';
import 'package:kaizen_auto/features/settings/presentation/controllers/settings_state.dart';

/// Manages loading and saving shop profile settings for PDF invoices.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required this._getShopSettingsUseCase,
    required this._saveShopSettingsUseCase,
  }) : super(const SettingsState());

  final GetShopSettingsUseCase _getShopSettingsUseCase;
  final SaveShopSettingsUseCase _saveShopSettingsUseCase;

  void loadSettings() {
    final settings = _getShopSettingsUseCase();
    emit(state.copyWith(shopSettings: settings, clearErrorMessage: true));
  }

  Future<bool> saveShopSettings({
    required String shopName,
    required String shopPhone,
    required String shopAddress,
  }) async {
    emit(state.copyWith(isSaving: true, clearErrorMessage: true));
    final updated = ShopSettings(
      shopName: shopName.trim(),
      shopPhone: shopPhone.trim(),
      shopAddress: shopAddress.trim(),
    );
    try {
      await _saveShopSettingsUseCase(updated);
      emit(
        state.copyWith(
          shopSettings: updated,
          isSaving: false,
          saveSuccessTick: state.saveSuccessTick + 1,
          clearErrorMessage: true,
        ),
      );
      return true;
    } catch (_) {
      emit(
        state.copyWith(
          isSaving: false,
          errorMessage: 'تعذر حفظ بيانات المحل، يرجى المحاولة مرة أخرى',
        ),
      );
      return false;
    }
  }
}
