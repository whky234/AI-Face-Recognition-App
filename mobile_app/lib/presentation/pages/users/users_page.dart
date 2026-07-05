import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../domain/entities/entities.dart';
import '../../blocs/users/users_bloc.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  @override
  void initState() {
    super.initState();
    context.read<UsersBloc>().add(const UsersLoadRequested());
  }

  Future<void> _editUser(UserEntity user) async {
    final employeeId = TextEditingController(text: user.employeeId);
    final name = TextEditingController(text: user.name);
    final department = TextEditingController(text: user.department);
    final email = TextEditingController(text: user.email ?? '');
    final phone = TextEditingController(text: user.phone ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit User'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: employeeId,
                decoration: const InputDecoration(labelText: 'Employee ID'),
              ),
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              TextField(
                controller: department,
                decoration: const InputDecoration(labelText: 'Department'),
              ),
              TextField(
                controller: email,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: phone,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved != true || !mounted) return;

    final emailText = email.text.trim();
    final phoneText = phone.text.trim();
    context.read<UsersBloc>().add(UsersUpdateRequested(
          userId: user.id,
          employeeId: employeeId.text.trim(),
          name: name.text.trim(),
          department: department.text.trim(),
          email: emailText.isEmpty ? null : emailText,
          phone: phoneText.isEmpty ? null : phoneText,
        ));
  }

  Future<void> _confirmDelete(UserEntity user) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Delete ${user.name} (${user.employeeId})?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    context.read<UsersBloc>().add(UsersDeleteRequested(user.id));
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('yyyy-MM-dd');
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Registered Users',
                  style: Theme.of(context).textTheme.headlineSmall),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () =>
                    context.read<UsersBloc>().add(const UsersLoadRequested()),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'View, edit, or delete users registered in the system.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: BlocConsumer<UsersBloc, UsersState>(
              listener: (context, state) {
                if (state is UsersFailure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message)),
                  );
                }
              },
              builder: (context, state) {
                if (state is UsersLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is UsersLoaded) {
                  if (state.users.isEmpty) {
                    return const Center(child: Text('No registered users'));
                  }
                  return ListView.separated(
                    itemCount: state.users.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final u = state.users[i];
                      return ListTile(
                        leading: CircleAvatar(
                          child: Text(u.name.isNotEmpty ? u.name[0] : '?'),
                        ),
                        title: Text(u.name),
                        subtitle: Text(
                          '${u.employeeId} · ${u.department}\n'
                          '${u.email ?? "—"} · ${u.phone ?? "—"}\n'
                          'Registered ${df.format(u.createdAt)}',
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _editUser(u),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _confirmDelete(u),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }
                if (state is UsersFailure) {
                  return Center(child: Text(state.message));
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
        ],
      ),
    );
  }
}
