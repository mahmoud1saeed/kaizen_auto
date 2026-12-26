import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen_auto/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:kaizen_auto/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:kaizen_auto/features/settings/domain/entities/shop_settings.dart';
import 'package:kaizen_auto/features/settings/domain/repositories/settings_repository.dart';
import 'package:kaizen_auto/features/settings/domain/usecases/get_shop_settings_usecase.dart';
import 'package:kaizen_auto/features/settings/domain/usecases/save_shop_settings_usecase.dart';
import 'package:kaizen_auto/features/settings/presentation/controllers/settings_cubit.dart';
import 'package:kaizen_auto/features/settings/presentation/controllers/settings_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingSettingsRepository implements SettingsRepository {
  @override
  ShopSettings getShopSettings() => const ShopSettings();

  @override
  Future<void> saveShopSettings(ShopSettings settings) async {
    throw Exception('disk full');
  }
}

void main() {
  late SettingsLocalDataSource dataSource;
  late SettingsRepositoryImpl repository;
  late GetShopSettingsUseCase getUseCase;
  late SaveShopSettingsUseCase saveUseCase;
  late SettingsCubit cubit;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    dataSource = SettingsLocalDataSource(prefs: prefs);
    repository = SettingsRepositoryImpl(localDataSource: dataSource);
    getUseCase = GetShopSettingsUseCase(repository: repository);
    saveUseCase = SaveShopSettingsUseCase(repository: repository);
    cubit = SettingsCubit(
      getShopSettingsUseCase: getUseCase,
      saveShopSettingsUseCase: saveUseCase,
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  group('Settings persistence', () {
    test('returns empty defaults with Kaizen Auto display name', () {
      final settings = dataSource.getShopSettings();
      expect(settings.shopName, '');
      expect(settings.shopPhone, '');
      expect(settings.shopAddress, '');
      expect(settings.displayShopName, 'Kaizen Auto');
    });

    test('saves and reloads trimmed shop fields', () async {
      await saveUseCase(
        const ShopSettings(
          shopName: '  كايزن أوتو  ',
          shopPhone: '  01012345678 ',
          shopAddress: '  مدينة نصر، القاهرة  ',
        ),
      );

      final reloaded = dataSource.getShopSettings();
      expect(reloaded.shopName, 'كايزن أوتو');
      expect(reloaded.shopPhone, '01012345678');
      expect(reloaded.shopAddress, 'مدينة نصر، القاهرة');
      expect(reloaded.displayShopName, 'كايزن أوتو');
    });
  });

  group('SettingsCubit', () {
    test('loads persisted settings into state', () async {
      await dataSource.saveShopSettings(
        const ShopSettings(
          shopName: 'مركز النور',
          shopPhone: '01200000000',
          shopAddress: 'المعادي',
        ),
      );

      cubit.loadSettings();
      expect(cubit.state.shopSettings.shopName, 'مركز النور');
      expect(cubit.state.shopSettings.shopPhone, '01200000000');
      expect(cubit.state.shopSettings.shopAddress, 'المعادي');
      expect(cubit.state.errorMessage, isNull);
    });

    test(
      'emits saving then updated trimmed state on successful save',
      () async {
        final states = <SettingsState>[];
        final sub = cubit.stream.listen(states.add);

        final ok = await cubit.saveShopSettings(
          shopName: '  ورشة الأمل  ',
          shopPhone: ' 01198765432 ',
          shopAddress: ' الجيزة  ',
        );
        await pumpEventQueue();
        await sub.cancel();

        expect(ok, isTrue);
        expect(states.length, 2);
        expect(states.first.isSaving, isTrue);
        expect(states.last.isSaving, isFalse);
        expect(states.last.saveSuccessTick, 1);
        expect(states.last.errorMessage, isNull);
        expect(states.last.shopSettings.shopName, 'ورشة الأمل');
        expect(states.last.shopSettings.shopPhone, '01198765432');
        expect(states.last.shopSettings.shopAddress, 'الجيزة');
      },
    );

    test(
      'emits Arabic error message and returns false on save failure',
      () async {
        final failingRepo = _FailingSettingsRepository();
        final failingCubit = SettingsCubit(
          getShopSettingsUseCase: GetShopSettingsUseCase(
            repository: failingRepo,
          ),
          saveShopSettingsUseCase: SaveShopSettingsUseCase(
            repository: failingRepo,
          ),
        );
        final states = <SettingsState>[];
        final sub = failingCubit.stream.listen(states.add);

        final ok = await failingCubit.saveShopSettings(
          shopName: 'Test',
          shopPhone: '010',
          shopAddress: 'Addr',
        );
        await pumpEventQueue();
        await sub.cancel();
        await failingCubit.close();

        expect(ok, isFalse);
        expect(states.first.isSaving, isTrue);
        expect(states.last.isSaving, isFalse);
        expect(states.last.saveSuccessTick, 0);
        expect(states.last.errorMessage, isNotNull);
      },
    );
  });
}
