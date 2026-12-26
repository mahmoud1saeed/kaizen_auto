import 'package:kaizen_auto/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:kaizen_auto/features/settings/domain/entities/shop_settings.dart';
import 'package:kaizen_auto/features/settings/domain/repositories/settings_repository.dart';

/// Implementation of [SettingsRepository] backed by [SettingsLocalDataSource].
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl({required this._localDataSource});

  final SettingsLocalDataSource _localDataSource;

  @override
  ShopSettings getShopSettings() => _localDataSource.getShopSettings();

  @override
  Future<void> saveShopSettings(ShopSettings settings) =>
      _localDataSource.saveShopSettings(settings);
}
