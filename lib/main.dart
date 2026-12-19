import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/api_constants.dart';
import 'data/repositories/user_repository_impl.dart';
import 'domain/repositories/user_repository.dart';
import 'presentation/ui/pages/users_page.dart';

void main() {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
    ),
  );

  runApp(App(repository: UserRepositoryImpl(dio: dio)));
}

class App extends StatelessWidget {
  const App({super.key, required this.repository});

  final UserRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<UserRepository>.value(
      value: repository,
      child: MaterialApp(
        title: 'Users',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        ),
        home: const UsersPage(),
      ),
    );
  }
}
