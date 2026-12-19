import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/repositories/user_repository.dart';
import '../../bloc/user_cubit.dart';
import '../../bloc/user_state.dart';
import '../widgets/message_view.dart';
import '../widgets/user_list.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          UserCubit(repository: context.read<UserRepository>())..fetchUsers(),
      child: const _UsersView(),
    );
  }
}

class _UsersView extends StatelessWidget {
  const _UsersView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      // RefreshIndicator lives outside the BlocBuilder so it is not rebuilt on
      // every state change; its Future completes when the fetch finishes.
      body: RefreshIndicator(
        onRefresh: () => context.read<UserCubit>().fetchUsers(),
        child: BlocBuilder<UserCubit, UserState>(
          builder: (context, state) => switch (state.status) {
            UserStatus.initial => const Center(
              child: CircularProgressIndicator(),
            ),
            // While refreshing, keep the current list; the RefreshIndicator
            // spinner already shows progress.
            UserStatus.loading when state.users.isNotEmpty => UserList(
              users: state.users,
            ),
            UserStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            UserStatus.success => UserList(users: state.users),
            UserStatus.empty => const MessageView(
              icon: Icons.people_outline,
              message: 'No users found.\nPull down to refresh.',
            ),
            UserStatus.failure => MessageView(
              icon: Icons.error_outline,
              message: state.errorMessage ?? 'Something went wrong.',
              onRetry: () => context.read<UserCubit>().fetchUsers(),
            ),
          },
        ),
      ),
    );
  }
}
