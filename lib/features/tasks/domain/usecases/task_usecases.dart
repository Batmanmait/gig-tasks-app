import '../entities/task.dart';
import '../repositories/task_repository.dart';

class WatchTasks {
  const WatchTasks(this._repository);
  final TaskRepository _repository;

  Stream<List<Task>> call(String uid) => _repository.watchTasks(uid);
}

class AddTask {
  const AddTask(this._repository);
  final TaskRepository _repository;

  Future<void> call(String uid, Task task) => _repository.addTask(uid, task);
}

class UpdateTask {
  const UpdateTask(this._repository);
  final TaskRepository _repository;

  Future<void> call(String uid, Task task) => _repository.updateTask(uid, task);
}

class DeleteTask {
  const DeleteTask(this._repository);
  final TaskRepository _repository;

  Future<void> call(String uid, String taskId) => _repository.deleteTask(uid, taskId);
}

class SetTaskCompleted {
  const SetTaskCompleted(this._repository);
  final TaskRepository _repository;

  Future<void> call(String uid, String taskId, bool isCompleted) =>
      _repository.setCompleted(uid, taskId, isCompleted);
}
