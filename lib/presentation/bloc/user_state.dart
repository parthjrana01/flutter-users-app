import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/user.dart';

part 'user_state.freezed.dart';

enum UserStatus { initial, loading, success, empty, failure }

@freezed
abstract class UserState with _$UserState {
  const factory UserState({
    @Default(UserStatus.initial) UserStatus status,
    @Default(<User>[]) List<User> users,
    String? errorMessage,
  }) = _UserState;
}
