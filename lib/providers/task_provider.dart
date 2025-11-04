import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:task_master_app/models/task_model.dart';

class TaskProvider with ChangeNotifier {
  List<TaskModel> _tasks = [];
  static const String _tasksKey = 'tasks_list_v1';

  List<TaskModel> get allTasks => _tasks;

  List<TaskModel> getTasksByStatus(TaskStatus status) {
    return _tasks.where((task) => task.status == status).toList();
  }

  void addTask(TaskModel task) {
    _tasks.add(task);
    _saveTasks();
    notifyListeners();
  }

  void updateTaskStatus(String id, TaskStatus newStatus) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      _tasks[index].status = newStatus;
      _saveTasks();
      notifyListeners();
    }
  }

  void updateTask(String id, String newText) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      _tasks[index].title = newText;
      _saveTasks();
      notifyListeners();
    }
  }

  void deleteTask(String id) {
    _tasks.removeWhere((task) => task.id == id);
    _saveTasks();
    notifyListeners();
  }

  Future<void> _saveTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> taskListJson =
          _tasks.map((task) => jsonEncode(task.toJson())).toList();
      await prefs.setStringList(_tasksKey, taskListJson);
    } catch (e) {
      debugPrint("Failed to save tasks: $e");
    }
  }

  Future<void> loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String>? taskListJson = prefs.getStringList(_tasksKey);

      if (taskListJson != null) {
        _tasks = taskListJson
            .map((taskString) =>
                TaskModel.fromJson(jsonDecode(taskString) as Map<String, dynamic>))
            .toList();
      } else {
        _tasks = [];
      }
    } catch (e) {
      debugPrint("Failed to load tasks: $e");
      _tasks = [];
    }
    notifyListeners();
  }
}
