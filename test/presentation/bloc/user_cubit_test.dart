import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandcup_project/core/error/failure.dart';
import 'package:sandcup_project/domain/entities/user.dart';
import 'package:sandcup_project/domain/repositories/user_repository.dart';
import 'package:sandcup_project/presentation/bloc/user_cubit.dart';
import 'package:sandcup_project/presentation/bloc/user_state.dart';

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late MockUserRepository repository;

  const users = [
    User(
      id: 1,
      name: 'Leanne Graham',
      username: 'Bret',
      email: 'Sincere@april.biz',
      phone: '1-770-736-8031 x56442',
      website: 'hildegard.org',
    ),
    User(
      id: 2,
      name: 'Ervin Howell',
      username: 'Antonette',
      email: 'Shanna@melissa.tv',
      phone: '010-692-6593 x09125',
      website: 'anastasia.net',
    ),
  ];

  setUp(() => repository = MockUserRepository());

  test('initial state is UserStatus.initial with no users and no error', () {
    expect(
      UserCubit(repository: repository).state,
      const UserState(
        status: UserStatus.initial,
        users: [],
        errorMessage: null,
      ),
    );
  });

  group('fetchUsers', () {
    blocTest<UserCubit, UserState>(
      'emits [loading, success] when the repository returns users',
      setUp: () =>
          when(() => repository.fetchUsers())
              .thenAnswer((_) async => const Right(users)),
      build: () => UserCubit(repository: repository),
      act: (cubit) => cubit.fetchUsers(),
      expect: () => const [
        UserState(status: UserStatus.loading),
        UserState(status: UserStatus.success, users: users),
      ],
      verify: (_) => verify(() => repository.fetchUsers()).called(1),
    );

    blocTest<UserCubit, UserState>(
      'emits [loading, empty] when the repository returns an empty list',
      setUp: () =>
          when(() => repository.fetchUsers())
              .thenAnswer((_) async => const Right(<User>[])),
      build: () => UserCubit(repository: repository),
      act: (cubit) => cubit.fetchUsers(),
      expect: () => const [
        UserState(status: UserStatus.loading),
        UserState(status: UserStatus.empty),
      ],
    );

    blocTest<UserCubit, UserState>(
      'emits [loading, failure] with the failure message on error',
      setUp: () => when(() => repository.fetchUsers())
          .thenAnswer((_) async => const Left(NetworkFailure('No internet'))),
      build: () => UserCubit(repository: repository),
      act: (cubit) => cubit.fetchUsers(),
      expect: () => const [
        UserState(status: UserStatus.loading),
        UserState(status: UserStatus.failure, errorMessage: 'No internet'),
      ],
    );

    blocTest<UserCubit, UserState>(
      'keeps existing users while refreshing, then replaces them',
      setUp: () =>
          when(() => repository.fetchUsers())
              .thenAnswer((_) async => Right([users.first])),
      build: () => UserCubit(repository: repository),
      seed: () => const UserState(status: UserStatus.success, users: users),
      act: (cubit) => cubit.fetchUsers(),
      expect: () => [
        const UserState(status: UserStatus.loading, users: users),
        UserState(status: UserStatus.success, users: [users.first]),
      ],
    );

    blocTest<UserCubit, UserState>(
      'clears users and error state correctly when a refresh fails',
      setUp: () =>
          when(() => repository.fetchUsers())
              .thenAnswer((_) async => const Left(SimulatedFailure('boom'))),
      build: () => UserCubit(repository: repository),
      seed: () => const UserState(status: UserStatus.success, users: users),
      act: (cubit) => cubit.fetchUsers(),
      expect: () => const [
        UserState(status: UserStatus.loading, users: users),
        UserState(status: UserStatus.failure, errorMessage: 'boom'),
      ],
    );

    blocTest<UserCubit, UserState>(
      'resets errorMessage to null on a successful retry',
      setUp: () =>
          when(() => repository.fetchUsers())
              .thenAnswer((_) async => const Right(users)),
      build: () => UserCubit(repository: repository),
      seed: () =>
          const UserState(status: UserStatus.failure, errorMessage: 'boom'),
      act: (cubit) => cubit.fetchUsers(),
      expect: () => const [
        UserState(status: UserStatus.loading),
        UserState(status: UserStatus.success, users: users),
      ],
    );

    late Completer<Either<Failure, List<User>>> completer;
    blocTest<UserCubit, UserState>(
      'ignores calls while a request is already in flight',
      setUp: () {
        completer = Completer();
        when(() => repository.fetchUsers()).thenAnswer((_) => completer.future);
      },
      build: () => UserCubit(repository: repository),
      act: (cubit) async {
        final first = cubit.fetchUsers();
        await cubit.fetchUsers();
        await cubit.fetchUsers();
        completer.complete(const Right(users));
        await first;
      },
      expect: () => const [
        UserState(status: UserStatus.loading),
        UserState(status: UserStatus.success, users: users),
      ],
      verify: (_) => verify(() => repository.fetchUsers()).called(1),
    );
  });
}
