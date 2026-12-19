import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../../core/error/failure.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl({required this._dio});

  /// Every [failEvery]-th call returns a [SimulatedFailure] without hitting
  /// the network, then the counter resets.
  static const int failEvery = 5;

  final Dio _dio;
  int _requestCount = 0;

  @override
  Future<Either<Failure, List<User>>> fetchUsers() async {
    _requestCount++;
    if (_requestCount >= failEvery) {
      _requestCount = 0;
      return const Left(SimulatedFailure());
    }

    try {
      final response = await _dio.get<List<dynamic>>(ApiConstants.users);
      final data = response.data;
      if (data == null) return const Left(ServerFailure());

      final users = data
          .map((json) => User.fromJson(json as Map<String, dynamic>))
          .toList(growable: false);
      return Right(users);
    } on DioException catch (e) {
      return Left(_mapDioException(e));
    } on TypeError {
      // Thrown by the `as` casts in fromJson when the payload shape is wrong.
      return const Left(ParsingFailure());
    } on FormatException {
      return const Left(ParsingFailure());
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  Failure _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const NetworkFailure('The request timed out. Please try again.');
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        return ServerFailure(
          code == null
              ? 'Server error. Please try again later.'
              : 'Server error ($code). Please try again later.',
        );
      case DioExceptionType.badCertificate:
        return const NetworkFailure(
          'Secure connection could not be established.',
        );
      case DioExceptionType.cancel:
        return const UnexpectedFailure('Request was cancelled.');
      case DioExceptionType.unknown:
        // Malformed JSON surfaces here wrapped by Dio.
        if (e.error is FormatException) return const ParsingFailure();
        return const UnexpectedFailure();
    }
  }
}
