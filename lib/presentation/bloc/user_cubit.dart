import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/user_repository.dart';
import 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  UserCubit({required this._repository}) : super(const UserState());

  final UserRepository _repository;

  /// Fetches users from the repository.
  ///
  /// Calls made while a request is already in flight are ignored, so taps on
  /// Retry or repeated pull-to-refresh gestures never cause duplicate requests.
  /// Existing users are kept during loading so a refresh doesn't blank the list.
  Future<void> fetchUsers() async {
    if (state.status == UserStatus.loading) return;

    emit(state.copyWith(status: UserStatus.loading, errorMessage: null));

    final result = await _repository.fetchUsers();
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: UserStatus.failure,
          users: const [],
          errorMessage: failure.message,
        ),
      ),
      (users) => emit(
        state.copyWith(
          status: users.isEmpty ? UserStatus.empty : UserStatus.success,
          users: users,
          errorMessage: null,
        ),
      ),
    );
  }
}
