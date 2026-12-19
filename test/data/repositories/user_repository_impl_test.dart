import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandcup_project/core/error/failure.dart';
import 'package:sandcup_project/data/repositories/user_repository_impl.dart';
import 'package:sandcup_project/domain/entities/user.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio dio;
  late UserRepositoryImpl repository;

  final payload = [
    {
      'id': 1,
      'name': 'Leanne Graham',
      'username': 'Bret',
      'email': 'Sincere@april.biz',
      'address': {
        'street': 'Kulas Light',
        'suite': 'Apt. 556',
        'city': 'Gwenborough',
        'zipcode': '92998-3874',
        'geo': {'lat': '-37.3159', 'lng': '81.1496'},
      },
      'phone': '1-770-736-8031 x56442',
      'website': 'hildegard.org',
      'company': {
        'name': 'Romaguera-Crona',
        'catchPhrase': 'Multi-layered client-server neural-net',
        'bs': 'harness real-time e-markets',
      },
    },
  ];

  void stubResponse(Object? data) {
    when(() => dio.get<List<dynamic>>(any())).thenAnswer(
      (_) async => Response(
        data: data as List<dynamic>?,
        statusCode: 200,
        requestOptions: RequestOptions(path: '/users'),
      ),
    );
  }

  setUp(() {
    dio = MockDio();
    repository = UserRepositoryImpl(dio: dio);
  });

  test('parses users from the API response', () async {
    stubResponse(payload);

    final result = await repository.fetchUsers();

    final users = result.getOrElse(() => fail('expected Right'));
    expect(users, hasLength(1));
    expect(users.first, User.fromJson(payload.first));
    expect(users.first.address?.geo?.lat, '-37.3159');
    expect(users.first.company?.name, 'Romaguera-Crona');
  });

  test(
    'every 5th call fails without hitting the API, then the counter resets',
    () async {
      stubResponse(payload);

      final results = [
        for (var i = 0; i < 10; i++) await repository.fetchUsers(),
      ];

      for (var i = 0; i < results.length; i++) {
        final shouldFail = (i + 1) % UserRepositoryImpl.failEvery == 0;
        expect(results[i].isLeft(), shouldFail, reason: 'call #${i + 1}');
      }
      results[4].fold(
        (f) => expect(f, isA<SimulatedFailure>()),
        (_) => fail('expected Left'),
      );
      verify(() => dio.get<List<dynamic>>(any())).called(8);
    },
  );

  test('maps a connection error to NetworkFailure', () async {
    when(() => dio.get<List<dynamic>>(any())).thenThrow(
      DioException(
        type: DioExceptionType.connectionError,
        requestOptions: RequestOptions(path: '/users'),
      ),
    );

    final result = await repository.fetchUsers();

    result.fold(
      (f) => expect(f, isA<NetworkFailure>()),
      (_) => fail('expected Left'),
    );
  });

  test('maps a malformed payload to ParsingFailure', () async {
    stubResponse([
      {'id': 'not-an-int', 'name': 42},
    ]);

    final result = await repository.fetchUsers();

    result.fold(
      (f) => expect(f, isA<ParsingFailure>()),
      (_) => fail('expected Left'),
    );
  });
}
