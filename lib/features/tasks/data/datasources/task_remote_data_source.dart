import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/task.dart';
import '../models/task_model.dart';

/// Tasks live at users/{uid}/tasks/{taskId}, so each user only ever touches
/// their own data (enforced again by firestore.rules).
class TaskRemoteDataSource {
  const TaskRemoteDataSource(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _tasks(String uid) =>
      _db.collection('users').doc(uid).collection('tasks');

  Stream<List<Task>> watchTasks(String uid) {
    return _tasks(uid)
        .orderBy('dueDate')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(TaskModel.fromDoc).toList());
  }

  Future<void> addTask(String uid, Task task) {
    final doc = task.id.isEmpty ? _tasks(uid).doc() : _tasks(uid).doc(task.id);
    return _write(doc.set(TaskModel.toMap(task)));
  }

  Future<void> updateTask(String uid, Task task) {
    return _write(
      _tasks(uid).doc(task.id).set(TaskModel.toMap(task), SetOptions(merge: true)),
    );
  }

  Future<void> deleteTask(String uid, String taskId) =>
      _write(_tasks(uid).doc(taskId).delete());

  Future<void> setCompleted(String uid, String taskId, bool isCompleted) =>
      _write(_tasks(uid).doc(taskId).update({'isCompleted': isCompleted}));

  /// With offline persistence on, a write is saved locally right away but the
  /// future only completes once the server confirms it. When the device is
  /// offline that can take a long time, so we stop waiting after a few
  /// seconds. The write stays queued and syncs automatically later.
  Future<void> _write(Future<void> write) async {
    try {
      await write.timeout(const Duration(seconds: 6));
    } on TimeoutException {
      // Queued offline; nothing to report.
    } on FirebaseException catch (e) {
      throw ServerFailure(_messageFor(e.code));
    }
  }

  String _messageFor(String code) {
    switch (code) {
      case 'permission-denied':
        return 'You do not have permission to do that.';
      case 'unavailable':
        return 'Network unavailable. Your change will sync when you are back online.';
      default:
        return genericErrorMessage;
    }
  }
}
