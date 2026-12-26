import 'package:kaizen_auto/features/settings/domain/entities/shop_settings.dart';
import 'package:kaizen_auto/features/settings/domain/repositories/settings_repository.dart';

/// Reads stored shop details for settings UI and PDF invoice headers.
class GetShopSettingsUseCase {
  const GetShopSettingsUseCase({required this._repository});

  final SettingsRepository _repository;

  ShopSettings call() => _repository.getShopSettings();
}
