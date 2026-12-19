import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/user.dart';
import 'user_tile.dart';

class UserList extends StatelessWidget {
  const UserList({super.key, required this.users});

  final List<User> users;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.separated(
        // Always scrollable so pull-to-refresh works even with few items.
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: users.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (_, index) {
          final user = users[index];
          return UserTile(key: ValueKey(user.id), user: user);
        },
      ),
    );
  }
}
