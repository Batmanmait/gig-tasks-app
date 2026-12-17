import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/date_helpers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/task.dart';
import '../providers/task_providers.dart';
import '../widgets/filter_bar.dart';
import '../widgets/task_card.dart';
import 'task_form_page.dart';

class TaskListPage extends ConsumerStatefulWidget {
  const TaskListPage({super.key});

  @override
  ConsumerState<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends ConsumerState<TaskListPage> {
  /// Ids swiped away, hidden at once so the Dismissible leaves the tree
  /// immediately (the database update arrives a moment later).
  final Set<String> _hidden = {};

  void _snack(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  void _openForm([Task? task]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TaskFormPage(task: task)),
    );
  }

  void _delete(Task task) {
    final controller = ref.read(taskControllerProvider.notifier);
    setState(() => _hidden.add(task.id));
    controller.delete(task.id);
    _snack(
      'Task deleted',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          if (mounted) setState(() => _hidden.remove(task.id));
          controller.add(task);
        },
      ),
    );
  }

  Future<void> _confirmSignOut() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You can log back in any time.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    ref.invalidate(taskFilterProvider);
    await ref.read(authControllerProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context) {
    // One place that reports errors from create / update / delete / toggle.
    ref.listen<AsyncValue<void>>(taskControllerProvider, (previous, next) {
      if (next.hasError && !next.isLoading) _snack(messageFromError(next.error));
    });

    final allTasks = ref.watch(tasksProvider);
    final visible = ref.watch(visibleTasksProvider);
    final filter = ref.watch(taskFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My tasks'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: _confirmSignOut,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New task'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              children: [
                _Summary(tasks: allTasks.valueOrNull ?? const []),
                const FilterBar(),
                Expanded(
                  child: visible.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, _) => _Message(
                      icon: Icons.cloud_off_rounded,
                      title: 'Could not load your tasks',
                      subtitle: 'Check your connection and try again.',
                      actionLabel: 'Retry',
                      onAction: () => ref.invalidate(tasksProvider),
                    ),
                    data: (tasks) {
                      final shown = tasks.where((t) => !_hidden.contains(t.id)).toList();
                      if (shown.isEmpty) {
                        final hasAny = (allTasks.valueOrNull ?? const []).isNotEmpty;
                        return hasAny && filter.isActive
                            ? _Message(
                                icon: Icons.filter_alt_off_rounded,
                                title: 'No tasks match these filters',
                                subtitle: 'Try a different status or priority.',
                                actionLabel: 'Clear filters',
                                onAction: ref.read(taskFilterProvider.notifier).clear,
                              )
                            : const _Message(
                                icon: Icons.task_alt_rounded,
                                title: 'No tasks yet',
                                subtitle: 'Tap "New task" to add your first gig.',
                              );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: shown.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final task = shown[index];
                          return Dismissible(
                            key: ValueKey(task.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.errorContainer,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                Icons.delete_outline,
                                color: Theme.of(context).colorScheme.onErrorContainer,
                              ),
                            ),
                            onDismissed: (_) => _delete(task),
                            child: TaskCard(
                              task: task,
                              onTap: () => _openForm(task),
                              onToggle: () =>
                                  ref.read(taskControllerProvider.notifier).toggle(task),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.tasks});
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final today = dateOnly(DateTime.now());
    final pending = tasks.where((t) => !t.isCompleted).toList();
    final overdue = pending.where((t) => t.dueDate.isBefore(today)).length;
    final done = tasks.length - pending.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text.rich(
          TextSpan(
            style: Theme.of(context).textTheme.titleMedium,
            children: [
              TextSpan(
                text: '${pending.length} to do',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: '  \u00b7  $done done',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              if (overdue > 0)
                TextSpan(
                  text: '  \u00b7  $overdue overdue',
                  style: TextStyle(color: scheme.error, fontWeight: FontWeight.w600),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: scheme.outline),
            const SizedBox(height: 12),
            Text(title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant)),
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
