import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/providers/firebase_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/task_remote_data_source.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_filter.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/usecases/task_usecases.dart';

// ---- dependency wiring ----------------------------------------------------

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => TaskRepositoryImpl(TaskRemoteDataSource(ref.watch(firestoreProvider))),
);

final watchTasksProvider =
    Provider((ref) => WatchTasks(ref.watch(taskRepositoryProvider)));
final addTaskProvider = Provider((ref) => AddTask(ref.watch(taskRepositoryProvider)));
final updateTaskProvider =
    Provider((ref) => UpdateTask(ref.watch(taskRepositoryProvider)));
final deleteTaskProvider =
    Provider((ref) => DeleteTask(ref.watch(taskRepositoryProvider)));
final setTaskCompletedProvider =
    Provider((ref) => SetTaskCompleted(ref.watch(taskRepositoryProvider)));

// ---- state ----------------------------------------------------------------

/// Live list of the signed-in user's tasks (sorted by due date by Firestore).
final tasksProvider = StreamProvider<List<Task>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const <Task>[]);
  return ref.watch(watchTasksProvider)(uid);
});

class TaskFilterNotifier extends Notifier<TaskFilter> {
  @override
  TaskFilter build() => const TaskFilter();

  void setPriority(Priority? priority) =>
      state = TaskFilter(priority: priority, status: state.status);

  void setStatus(StatusFilter status) =>
      state = TaskFilter(priority: state.priority, status: status);

  void clear() => state = const TaskFilter();
}

final taskFilterProvider =
    NotifierProvider<TaskFilterNotifier, TaskFilter>(TaskFilterNotifier.new);

/// Tasks after applying the chosen filters, sorted by due date.
final visibleTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final filter = ref.watch(taskFilterProvider);
  return ref.watch(tasksProvider).whenData(filter.apply);
});

/// Create / update / delete / toggle. The UI listens to this for errors.
class TaskController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  String _uid() {
    final uid = ref.read(currentUidProvider);
    if (uid == null) throw const Failure('Please sign in again.');
    return uid;
  }

  /// Runs [action] and returns true when it succeeded.
  Future<bool> _run(Future<void> Function(String uid) action) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => action(_uid()));
    return !state.hasError;
  }

  Future<bool> add(Task task) => _run((uid) => ref.read(addTaskProvider)(uid, task));

  Future<bool> edit(Task task) =>
      _run((uid) => ref.read(updateTaskProvider)(uid, task));

  Future<bool> delete(String taskId) =>
      _run((uid) => ref.read(deleteTaskProvider)(uid, taskId));

  Future<bool> toggle(Task task) => _run(
        (uid) => ref.read(setTaskCompletedProvider)(uid, task.id, !task.isCompleted),
      );
}

final taskControllerProvider =
    AsyncNotifierProvider<TaskController, void>(TaskController.new);
