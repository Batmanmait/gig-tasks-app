import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../tasks/presentation/pages/task_list_page.dart';
import '../providers/auth_providers.dart';
import 'auth_page.dart';

/// Shows the login screen or the task list depending on the auth state.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    return auth.when(
      data: (user) => user == null ? const AuthPage() : const TaskListPage(),
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) => const Scaffold(
        body: Center(child: Text('Could not check your session. Please restart the app.')),
      ),
    );
  }
}
