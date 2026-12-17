import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_remote_data_source.dart';

class TaskRepositoryImpl implements TaskRepository {
  const TaskRepositoryImpl(this._remote);
  final TaskRemoteDataSource _remote;

  @override
  Stream<List<Task>> watchTasks(String uid) => _remote.watchTasks(uid);

  @override
  Future<void> addTask(String uid, Task task) => _remote.addTask(uid, task);

  @override
  Future<void> updateTask(String uid, Task task) => _remote.updateTask(uid, task);

  @override
  Future<void> deleteTask(String uid, String taskId) => _remote.deleteTask(uid, taskId);

  @override
  Future<void> setCompleted(String uid, String taskId, bool isCompleted) =>
      _remote.setCompleted(uid, taskId, isCompleted);
}
