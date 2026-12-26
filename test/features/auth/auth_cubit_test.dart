import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen_auto/features/auth/data/datasources/pin_local_datasource.dart';
import 'package:kaizen_auto/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kaizen_auto/features/auth/presentation/controllers/auth_cubit.dart';
import 'package:kaizen_auto/features/auth/presentation/controllers/auth_state.dart';

import '../../helpers/fake_secure_storage_client.dart';

void main() {
  late FakeSecureStorageClient storage;
  late PinLocalDataSource localDataSource;
  late AuthCubit cubit;

  setUp(() {
    storage = FakeSecureStorageClient();
    localDataSource = PinLocalDataSource(storage: storage);
    cubit = AuthCubit(
      repository: AuthRepositoryImpl(localDataSource: localDataSource),
    );
  });

  tearDown(() => cubit.close());

  group('initialize', () {
    test('starts initialized and unlocked when PIN is disabled', () async {
      await cubit.initialize();

      expect(
        cubit.state,
        const AuthState(isInitialized: true, isEnabled: false, isLocked: false),
      );
    });

    test('starts initialized and locked when PIN is enabled', () async {
      await localDataSource.savePin('1234');

      await cubit.initialize();

      expect(
        cubit.state,
        const AuthState(isInitialized: true, isEnabled: true, isLocked: true),
      );
    });
  });

  group('enablePin', () {
    test('enables lock with a valid 4-digit PIN and stays unlocked', () async {
      final error = await cubit.enablePin('4321');

      expect(error, isNull);
      expect(cubit.state.isEnabled, isTrue);
      expect(cubit.state.isLocked, isFalse);
      expect(cubit.state.isBusy, isFalse);
      expect(cubit.state.errorMessage, isNull);
      expect(await localDataSource.isPinEnabled(), isTrue);
    });

    test('returns validation error for invalid PIN format', () async {
      final error = await cubit.enablePin('12a');

      expect(error, 'يجب أن يتكون رمز PIN من 4 أرقام');
      expect(cubit.state.isEnabled, isFalse);
      expect(cubit.state.isBusy, isFalse);
      expect(cubit.state.errorMessage, error);
      expect(await localDataSource.isPinEnabled(), isFalse);
    });
  });

  group('unlock', () {
    test('sets error and stays locked on wrong PIN', () async {
      await cubit.enablePin('1234');
      cubit.lockSession();

      final ok = await cubit.unlock('9999');

      expect(ok, isFalse);
      expect(cubit.state.isLocked, isTrue);
      expect(cubit.state.isBusy, isFalse);
      expect(cubit.state.errorMessage, 'رمز PIN غير صحيح، حاول مرة أخرى');
    });

    test('unlocks and clears error on valid PIN', () async {
      await cubit.enablePin('1234');
      cubit.lockSession();
      await cubit.unlock('0000');

      final ok = await cubit.unlock('1234');

      expect(ok, isTrue);
      expect(cubit.state.isLocked, isFalse);
      expect(cubit.state.isBusy, isFalse);
      expect(cubit.state.errorMessage, isNull);
    });
  });

  group('changePin', () {
    test('replaces stored PIN when current and new PINs are valid', () async {
      await cubit.enablePin('1234');

      final error = await cubit.changePin(currentPin: '1234', newPin: '5678');

      expect(error, isNull);
      expect(cubit.state.isBusy, isFalse);
      expect(cubit.state.errorMessage, isNull);
      expect(await localDataSource.verifyPin('1234'), isFalse);
      expect(await localDataSource.verifyPin('5678'), isTrue);
    });

    test('returns error when current PIN is wrong', () async {
      await cubit.enablePin('1234');

      final error = await cubit.changePin(currentPin: '0000', newPin: '5678');

      expect(error, 'رمز PIN الحالي غير صحيح');
      expect(cubit.state.errorMessage, error);
      expect(await localDataSource.verifyPin('1234'), isTrue);
    });
  });

  group('disablePin', () {
    test('returns error and keeps lock enabled on wrong PIN', () async {
      await cubit.enablePin('1234');

      final error = await cubit.disablePin('9999');

      expect(error, 'رمز PIN غير صحيح');
      expect(cubit.state.isEnabled, isTrue);
      expect(cubit.state.errorMessage, error);
      expect(await localDataSource.isPinEnabled(), isTrue);
    });

    test('disables lock and clears stored hash on valid PIN', () async {
      await cubit.enablePin('1234');

      final error = await cubit.disablePin('1234');

      expect(error, isNull);
      expect(cubit.state.isEnabled, isFalse);
      expect(cubit.state.isLocked, isFalse);
      expect(cubit.state.isBusy, isFalse);
      expect(cubit.state.errorMessage, isNull);
      expect(await localDataSource.isPinEnabled(), isFalse);
    });
  });

  group('lockSession', () {
    test('does nothing when PIN lock is disabled', () {
      cubit.lockSession();

      expect(cubit.state.isLocked, isFalse);
    });

    test('locks enabled session and ignores redundant lock calls', () async {
      await cubit.enablePin('1234');
      final emitted = <AuthState>[];
      final sub = cubit.stream.listen(emitted.add);

      cubit.lockSession();
      cubit.lockSession();
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.isLocked, isTrue);
      expect(cubit.state.errorMessage, isNull);
      expect(emitted, hasLength(1));
      await sub.cancel();
    });
  });
}
