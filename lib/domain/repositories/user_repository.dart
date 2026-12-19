import 'package:dartz/dartz.dart' show Either;

import '../../core/error/failure.dart';
import '../entities/user.dart';

abstract interface class UserRepository {
  Future<Either<Failure, List<User>>> fetchUsers();
}
