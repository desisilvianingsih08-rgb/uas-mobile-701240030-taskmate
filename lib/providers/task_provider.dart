
import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../services/database_helper.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _error;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get unfinishedCount =>
      _tasks.where((task) => !task.isCompleted).length;

  int get completedCount =>
      _tasks.where((task) => task.isCompleted).length;

  Future<void> loadTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tasks = await DatabaseHelper.instance.getAllTasks();
    } catch (e) {
      _error = 'Gagal mengambil data tugas.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    await DatabaseHelper.instance.insertTask(task);
    await loadTasks();
  }

  Future<void> updateTask(Task task) async {
    if (task.id == null) {
      throw Exception('ID tugas tidak ditemukan.');
    }

    await DatabaseHelper.instance.updateTask(task);
    await loadTasks();
  }

  Future<void> deleteTask(int id) async {
    await DatabaseHelper.instance.deleteTask(id);
    await loadTasks();
  }

  Future<void> toggleTask(Task task) async {
    final updatedTask = Task(
      id: task.id,
      title: task.title,
      subject: task.subject,
      description: task.description,
      deadline: task.deadline,
      isCompleted: !task.isCompleted,
    );

    await updateTask(updatedTask);
  }
}
