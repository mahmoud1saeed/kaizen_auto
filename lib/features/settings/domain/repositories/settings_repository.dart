import 'package:kaizen_auto/features/settings/domain/entities/shop_settings.dart';

/// Abstraction for persisting shop profile settings locally.
abstract interface class SettingsRepository {
  ShopSettings getShopSettings();

  Future<void> saveShopSettings(ShopSettings settings);
}
