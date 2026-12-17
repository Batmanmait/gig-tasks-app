import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/task.dart';

/// Converts between Firestore documents and the domain [Task].
class TaskModel {
  TaskModel._();

  static Task fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Task(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      dueDate: (data['dueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      priority: Priority.values.firstWhere(
        (p) => p.name == data['priority'],
        orElse: () => Priority.medium,
      ),
      isCompleted: (data['isCompleted'] as bool?) ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  static Map<String, dynamic> toMap(Task task) => {
        'title': task.title,
        'description': task.description,
        'dueDate': Timestamp.fromDate(task.dueDate),
        'priority': task.priority.name,
        'isCompleted': task.isCompleted,
        'createdAt': Timestamp.fromDate(task.createdAt),
      };
}
