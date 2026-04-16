import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/api.dart';

enum TaskStatus { idle, loading, loaded, error }

class TaskProvider extends ChangeNotifier {
  TaskStatus status = TaskStatus.idle;
  List<Task> tasks = [];
  String error = '';
  String filterStatus = 'all';
  String search = '';

  int get total => tasks.length;
  int get todoCount => tasks.where((t) => t.status == 'todo').length;
  int get inProgressCount => tasks.where((t) => t.status == 'in-progress').length;
  int get doneCount => tasks.where((t) => t.status == 'done').length;

  Future<void> fetch() async {
    status = TaskStatus.loading;
    notifyListeners();
    final res = await Api.getTasks(
      status: filterStatus == 'all' ? null : filterStatus,
      search: search.isEmpty ? null : search,
    );
    if (res['ok']) {
      final list = res['data']['data']['tasks'] as List;
      tasks = list.map((j) => Task.fromJson(j)).toList();
      status = TaskStatus.loaded;
    } else {
      error = res['data']['message'] ?? 'Gagal memuat';
      status = TaskStatus.error;
    }
    notifyListeners();
  }

  void setFilter(String s) {
    filterStatus = s;
    fetch();
  }

  void setSearch(String s) {
    search = s;
    fetch();
  }

  Future<bool> create(Map<String, dynamic> body) async {
    final res = await Api.createTask(body);
    if (res['ok']) await fetch();
    return res['ok'];
  }

  Future<bool> update(String id, Map<String, dynamic> body) async {
    final res = await Api.updateTask(id, body);
    if (res['ok']) await fetch();
    return res['ok'];
  }

  Future<bool> delete(String id) async {
    final res = await Api.deleteTask(id);
    if (res['ok']) {
      tasks.removeWhere((t) => t.id == id);
      notifyListeners();
    }
    return res['ok'];
  }

  Future<bool> toggleStatus(Task t) async {
    final next = t.status == 'todo'
        ? 'in-progress'
        : t.status == 'in-progress'
            ? 'done'
            : 'todo';
    return update(t.id, {'status': next});
  }

  void reset() {
    tasks = [];
    status = TaskStatus.idle;
    filterStatus = 'all';
    search = '';
    notifyListeners();
  }
}
