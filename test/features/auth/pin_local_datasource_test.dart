import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen_auto/core/routing/app_routes.dart';
import 'package:kaizen_auto/core/routing/auth_router_refresh.dart';
import 'package:kaizen_auto/features/auth/data/datasources/pin_local_datasource.dart';
import 'package:kaizen_auto/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kaizen_auto/features/auth/domain/entities/auth_exception.dart';
import 'package:kaizen_auto/features/auth/presentation/controllers/auth_state.dart';

import '../../helpers/fake_secure_storage_client.dart';

void main() {
  late FakeSecureStorageClient storage;
  late PinLocalDataSource dataSource;
  late AuthRepositoryImpl repository;

  setUp(() {
    storage = FakeSecureStorageClient();
    dataSource = PinLocalDataSource(storage: storage);
    repository = AuthRepositoryImpl(localDataSource: dataSource);
  });

  group('PinLocalDataSource & AuthRepositoryImpl', () {
    test(
      'stores SHA-256 hashed PIN instead of plaintext and enables lock',
      () async {
        await repository.enablePin('4826');

        final storedHash = storage.values[PinLocalDataSource.pinHashKey];
        final enabledFlag = storage.values[PinLocalDataSource.pinEnabledKey];

        expect(enabledFlag, 'true');
        expect(storedHash, isNotNull);
        expect(storedHash, isNot('4826'));
        expect(storedHash, PinLocalDataSource.hashPin('4826'));
        expect(storedHash!.length, 64);
        expect(await repository.isPinEnabled(), isTrue);
      },
    );

    test(
      'verifies matching PIN and rejects non-matching or malformed PINs',
      () async {
        await repository.enablePin('1357');

        expect(await repository.verifyPin('1357'), isTrue);
        expect(await repository.verifyPin('0000'), isFalse);
        expect(await repository.verifyPin('135'), isFalse);
        expect(await repository.verifyPin('13579'), isFalse);
        expect(await repository.verifyPin('13ab'), isFalse);
      },
    );

    test('rejects enabling with a PIN that is not exactly 4 digits', () async {
      await expectLater(
        () => repository.enablePin('123'),
        throwsA(isA<AuthException>()),
      );
      expect(await repository.isPinEnabled(), isFalse);
      expect(
        storage.values.containsKey(PinLocalDataSource.pinHashKey),
        isFalse,
      );
    });

    test(
      'disablePin verifies current PIN before clearing hash and flag',
      () async {
        await repository.enablePin('2468');

        await expectLater(
          () => repository.disablePin('9999'),
          throwsA(isA<AuthException>()),
        );
        expect(await repository.isPinEnabled(), isTrue);

        await repository.disablePin('2468');
        expect(await repository.isPinEnabled(), isFalse);
        expect(storage.values[PinLocalDataSource.pinEnabledKey], 'false');
        expect(
          storage.values.containsKey(PinLocalDataSource.pinHashKey),
          isFalse,
        );
      },
    );

    test(
      'changePin requires valid current PIN and replaces stored hash',
      () async {
        await repository.enablePin('1111');

        await expectLater(
          () => repository.changePin(currentPin: '2222', newPin: '3333'),
          throwsA(isA<AuthException>()),
        );
        expect(await repository.verifyPin('1111'), isTrue);

        await repository.changePin(currentPin: '1111', newPin: '3333');
        expect(await repository.verifyPin('1111'), isFalse);
        expect(await repository.verifyPin('3333'), isTrue);
      },
    );

    test(
      'isPinEnabled returns false if enabled flag exists without hash',
      () async {
        await storage.write(
          key: PinLocalDataSource.pinEnabledKey,
          value: 'true',
        );

        expect(await repository.isPinEnabled(), isFalse);
      },
    );
  });

  group('resolveAuthRedirect', () {
    test('redirects locked session to /lock and prevents redirect loops', () {
      const locked = AuthState(
        isInitialized: true,
        isEnabled: true,
        isLocked: true,
      );
      expect(
        resolveAuthRedirect(locked, AppRoutes.homePath),
        AppRoutes.lockPath,
      );
      expect(resolveAuthRedirect(locked, AppRoutes.lockPath), isNull);
    });

    test('redirects unlocked or disabled session away from /lock to /home', () {
      const unlocked = AuthState(
        isInitialized: true,
        isEnabled: true,
        isLocked: false,
      );
      const disabled = AuthState(
        isInitialized: true,
        isEnabled: false,
        isLocked: false,
      );
      expect(
        resolveAuthRedirect(unlocked, AppRoutes.lockPath),
        AppRoutes.homePath,
      );
      expect(resolveAuthRedirect(unlocked, AppRoutes.homePath), isNull);
      expect(
        resolveAuthRedirect(disabled, AppRoutes.lockPath),
        AppRoutes.homePath,
      );
      expect(resolveAuthRedirect(disabled, AppRoutes.homePath), isNull);
    });
  });
}
