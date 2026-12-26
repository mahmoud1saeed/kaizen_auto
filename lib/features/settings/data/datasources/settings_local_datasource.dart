import 'package:kaizen_auto/features/settings/domain/entities/shop_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local key-value data source backed by `SharedPreferences`.
class SettingsLocalDataSource {
  const SettingsLocalDataSource({required this._prefs});

  static const String _keyShopName = 'shopName';
  static const String _keyShopPhone = 'shopPhone';
  static const String _keyShopAddress = 'shopAddress';

  final SharedPreferences _prefs;

  ShopSettings getShopSettings() => ShopSettings(
    shopName: _prefs.getString(_keyShopName) ?? '',
    shopPhone: _prefs.getString(_keyShopPhone) ?? '',
    shopAddress: _prefs.getString(_keyShopAddress) ?? '',
  );

  Future<void> saveShopSettings(ShopSettings settings) async {
    await _prefs.setString(_keyShopName, settings.shopName);
    await _prefs.setString(_keyShopPhone, settings.shopPhone);
    await _prefs.setString(_keyShopAddress, settings.shopAddress);
  }
}
