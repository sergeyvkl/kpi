import 'dart:developer';

import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/api_service.dart';

class BoardController extends ChangeNotifier {
  final ApiService _api = ApiService();
  
  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _error;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Группировка по parent_id (папкам)
  Map<int, List<Task>> get columns {
    final map = <int, List<Task>>{};
    for (var task in _tasks) {
      map.putIfAbsent(task.parentId, () => []).add(task);
    }
    // Сортировка по order внутри каждой папки
    map.forEach((key, list) {
      list.sort((a, b) => a.order.compareTo(b.order));
    });
    return map;
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final rawData = await _api.fetchTasks();
      
      if (rawData.isNotEmpty) {
        _tasks = rawData.map((json) => Task.fromJson(json)).toList();
        log('Загружено ${_tasks.length} задач');
      } else {
        _error = 'Нет задач за выбранный период';
        _tasks = [];
      }
    } catch (e) {
      _error = 'Ошибка загрузки данных';
      _tasks = [];
      log('Ошибка: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ОСНОВНАЯ ЛОГИКА DRAG & DROP с защитой от дурака
  Future<void> moveTask({
    required Task task,
    required int newParentId,
    required int newOrder,
  }) async {
    // 1. СОХРАНЯЕМ ПРЕДЫДУЩЕЕ СОСТОЯНИЕ (для отката при ошибке сервера)
    final List<Task> oldTasksList = List.from(_tasks);

    // 2. ОПТИМИСТИЧНОЕ ОБНОВЛЕНИЕ UI (Drag становится мгновенным)
    _updateTasksListLocally(task, newParentId, newOrder);
    notifyListeners();

    try {
      // 3. ОТПРАВКА НА СЕРВЕР
      await _api.saveTaskField(
        taskId: task.id,
        parentId: newParentId,
        order: newOrder,
      );
      // Успех - ничего не делаем, UI уже обновлен
    } catch (e) {
      // 4. ЗАЩИТА ОТ ДУРАКА: Откат изменений
      _tasks = oldTasksList;
      _error = 'Не удалось переместить задачу. Попробуйте позже.';
      notifyListeners();
      
      // Сбросим ошибку через 3 секунды
      Future.delayed(const Duration(seconds: 3), () {
        _error = null;
        notifyListeners();
      });
    }
  }

  void _updateTasksListLocally(Task movedTask, int newParentId, int newOrder) {
    // Удаляем задачу со старого места
    _tasks.removeWhere((t) => t.id == movedTask.id);
    
    // Сдвигаем order у задач в новой колонке
    final tasksInNewColumn = _tasks.where((t) => t.parentId == newParentId).toList();
    for (var t in tasksInNewColumn) {
      if (t.order >= newOrder) {
        t.order = t.order + 1;
      }
    }
    
    // Создаем обновленную задачу
    final updatedTask = movedTask.copyWith(parentId: newParentId, order: newOrder);
    _tasks.add(updatedTask);
    
    // Корректируем order в старой колонке
    final tasksInOldColumn = _tasks.where((t) => t.parentId == movedTask.parentId).toList();
    tasksInOldColumn.sort((a, b) => a.order.compareTo(b.order));
    for (int i = 0; i < tasksInOldColumn.length; i++) {
      tasksInOldColumn[i].order = i + 1;
    }
  }
}