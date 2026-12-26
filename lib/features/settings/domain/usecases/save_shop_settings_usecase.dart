import 'package:kaizen_auto/features/settings/domain/entities/shop_settings.dart';
import 'package:kaizen_auto/features/settings/domain/repositories/settings_repository.dart';

/// Persists trimmed shop details to local preferences.
class SaveShopSettingsUseCase {
  const SaveShopSettingsUseCase({required this._repository});

  final SettingsRepository _repository;

  Future<void> call(ShopSettings settings) => _repository.saveShopSettings(
    ShopSettings(
      shopName: settings.shopName.trim(),
      shopPhone: settings.shopPhone.trim(),
      shopAddress: settings.shopAddress.trim(),
    ),
  );
}
