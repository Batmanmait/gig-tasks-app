import 'task.dart';

enum StatusFilter { all, active, completed }

/// What the user has chosen to see. Pure logic, easy to unit test.
class TaskFilter {
  const TaskFilter({this.priority, this.status = StatusFilter.all});

  final Priority? priority;
  final StatusFilter status;

  bool get isActive => priority != null || status != StatusFilter.all;

  /// Applies the filters and sorts by due date, earliest first.
  List<Task> apply(List<Task> tasks) {
    final result = tasks.where((task) {
      if (priority != null && task.priority != priority) return false;
      switch (status) {
        case StatusFilter.all:
          return true;
        case StatusFilter.active:
          return !task.isCompleted;
        case StatusFilter.completed:
          return task.isCompleted;
      }
    }).toList();

    result.sort((a, b) {
      final byDue = a.dueDate.compareTo(b.dueDate);
      return byDue != 0 ? byDue : a.createdAt.compareTo(b.createdAt);
    });
    return result;
  }
}
