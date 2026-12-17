import 'package:flutter_test/flutter_test.dart';
import 'package:gig_tasks/core/utils/date_helpers.dart';
import 'package:gig_tasks/features/tasks/domain/entities/task.dart';
import 'package:gig_tasks/features/tasks/domain/entities/task_filter.dart';

Task _task(String id, DateTime due, Priority priority, bool done) => Task(
      id: id,
      title: id,
      description: '',
      dueDate: due,
      priority: priority,
      isCompleted: done,
      createdAt: DateTime(2026, 1, 1),
    );

void main() {
  final tasks = [
    _task('c', DateTime(2026, 12, 20), Priority.low, false),
    _task('a', DateTime(2026, 12, 18), Priority.high, true),
    _task('b', DateTime(2026, 12, 19), Priority.high, false),
  ];

  List<String> ids(TaskFilter f) => f.apply(tasks).map((t) => t.id).toList();

  test('sorts by due date, earliest first', () {
    expect(ids(const TaskFilter()), ['a', 'b', 'c']);
  });

  test('filters by priority', () {
    expect(ids(const TaskFilter(priority: Priority.high)), ['a', 'b']);
  });

  test('filters by status', () {
    expect(ids(const TaskFilter(status: StatusFilter.completed)), ['a']);
    expect(ids(const TaskFilter(status: StatusFilter.active)), ['b', 'c']);
  });

  test('combines priority and status', () {
    expect(
      ids(const TaskFilter(priority: Priority.high, status: StatusFilter.active)),
      ['b'],
    );
  });

  test('describes due dates', () {
    final now = DateTime(2026, 12, 17, 10);
    expect(describeDue(DateTime(2026, 12, 17), isCompleted: false, now: now).label, 'Today');
    expect(describeDue(DateTime(2026, 12, 18), isCompleted: false, now: now).label, 'Tomorrow');
    final overdue = describeDue(DateTime(2026, 12, 10), isCompleted: false, now: now);
    expect(overdue.isOverdue, isTrue);
    expect(describeDue(DateTime(2026, 12, 10), isCompleted: true, now: now).isOverdue, isFalse);
  });
}
