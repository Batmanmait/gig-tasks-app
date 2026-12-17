import '../entities/task.dart';

abstract class TaskRepository {
  Stream<List<Task>> watchTasks(String uid);

  /// Creates the task. If [task.id] is empty a new id is generated.
  Future<void> addTask(String uid, Task task);
  Future<void> updateTask(String uid, Task task);
  Future<void> deleteTask(String uid, String taskId);
  Future<void> setCompleted(String uid, String taskId, bool isCompleted);
}
