// Private Project for GitHub Portfolio
// Task Manager Flutter Application - Task Service
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

/// Service class for managing tasks with local storage
class TaskService {
  static const String _tasksKey = 'tasks';
  static const String _settingsKey = 'settings';

  static final TaskService _instance = TaskService._internal();
  factory TaskService() => _instance;
  TaskService._internal();

  List<Task> _tasks = [];
  bool _isInitialized = false;

  /// Initialize the service and load tasks from storage
  Future<void> initialize() async {
    if (_isInitialized) return;

    await _loadTasks();
    _isInitialized = true;
  }

  /// Get all tasks
  List<Task> get tasks => List.unmodifiable(_tasks);

  /// Get tasks by status
  List<Task> getTasksByStatus(TaskStatus status) {
    return _tasks.where((task) => task.status == status).toList();
  }

  /// Get tasks by category
  List<Task> getTasksByCategory(TaskCategory category) {
    return _tasks.where((task) => task.category == category).toList();
  }

  /// Get tasks by priority
  List<Task> getTasksByPriority(TaskPriority priority) {
    return _tasks.where((task) => task.priority == priority).toList();
  }

  /// Get overdue tasks
  List<Task> get overdueTasks {
    return _tasks.where((task) => task.isOverdue).toList();
  }

  /// Get tasks due today
  List<Task> get tasksDueToday {
    final today = DateTime.now();
    return _tasks.where((task) {
      if (task.dueDate == null) return false;
      return task.dueDate!.year == today.year &&
          task.dueDate!.month == today.month &&
          task.dueDate!.day == today.day;
    }).toList();
  }

  /// Get tasks due this week
  List<Task> get tasksDueThisWeek {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));

    return _tasks.where((task) {
      if (task.dueDate == null) return false;
      return task.dueDate!.isAfter(
            weekStart.subtract(const Duration(days: 1)),
          ) &&
          task.dueDate!.isBefore(weekEnd.add(const Duration(days: 1)));
    }).toList();
  }

  /// Get completed tasks
  List<Task> get completedTasks {
    return _tasks.where((task) => task.isCompleted).toList();
  }

  /// Get pending tasks
  List<Task> get pendingTasks {
    return _tasks.where((task) => task.isPending).toList();
  }

  /// Get in-progress tasks
  List<Task> get inProgressTasks {
    return _tasks.where((task) => task.isInProgress).toList();
  }

  /// Search tasks by title or description
  List<Task> searchTasks(String query) {
    if (query.isEmpty) return _tasks;

    final lowercaseQuery = query.toLowerCase();
    return _tasks.where((task) {
      return task.title.toLowerCase().contains(lowercaseQuery) ||
          task.description.toLowerCase().contains(lowercaseQuery) ||
          task.tags.any((tag) => tag.toLowerCase().contains(lowercaseQuery));
    }).toList();
  }

  /// Get tasks with specific tags
  List<Task> getTasksByTags(List<String> tags) {
    return _tasks.where((task) {
      return tags.any((tag) => task.tags.contains(tag));
    }).toList();
  }

  /// Get all unique tags
  List<String> get allTags {
    final tags = <String>{};
    for (final task in _tasks) {
      tags.addAll(task.tags);
    }
    return tags.toList()..sort();
  }

  /// Get task statistics
  Map<String, int> get taskStatistics {
    final stats = <String, int>{
      'total': _tasks.length,
      'completed': completedTasks.length,
      'pending': pendingTasks.length,
      'inProgress': inProgressTasks.length,
      'overdue': overdueTasks.length,
      'dueToday': tasksDueToday.length,
    };

    // Category statistics
    for (final category in TaskCategory.values) {
      stats['category_${category.name}'] = getTasksByCategory(category).length;
    }

    // Priority statistics
    for (final priority in TaskPriority.values) {
      stats['priority_${priority.name}'] = getTasksByPriority(priority).length;
    }

    return stats;
  }

  /// Get completion rate
  double get completionRate {
    if (_tasks.isEmpty) return 0.0;
    return completedTasks.length / _tasks.length;
  }

  /// Get average completion time in days
  double get averageCompletionTime {
    final completedTasksWithDuration =
        completedTasks.where((task) => task.completedAt != null).toList();

    if (completedTasksWithDuration.isEmpty) return 0.0;

    final totalDays = completedTasksWithDuration
        .map((task) => task.completedAt!.difference(task.createdAt).inDays)
        .reduce((a, b) => a + b);

    return totalDays / completedTasksWithDuration.length;
  }

  /// Add a new task
  Future<void> addTask(Task task) async {
    _tasks.add(task);
    await _saveTasks();
  }

  /// Update an existing task
  Future<void> updateTask(Task task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      await _saveTasks();
    }
  }

  /// Delete a task
  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((task) => task.id == taskId);
    await _saveTasks();
  }

  /// Mark task as completed
  Future<void> completeTask(String taskId) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final updatedTask = task.copyWith(
      status: TaskStatus.completed,
      completedAt: DateTime.now(),
    );
    await updateTask(updatedTask);
  }

  /// Mark task as in progress
  Future<void> startTask(String taskId) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final updatedTask = task.copyWith(status: TaskStatus.inProgress);
    await updateTask(updatedTask);
  }

  /// Cancel a task
  Future<void> cancelTask(String taskId) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final updatedTask = task.copyWith(status: TaskStatus.cancelled);
    await updateTask(updatedTask);
  }

  /// Toggle task status between pending and in progress
  Future<void> toggleTaskStatus(String taskId) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final newStatus =
        task.isPending ? TaskStatus.inProgress : TaskStatus.pending;
    final updatedTask = task.copyWith(status: newStatus);
    await updateTask(updatedTask);
  }

  /// Update task priority
  Future<void> updateTaskPriority(String taskId, TaskPriority priority) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final updatedTask = task.copyWith(priority: priority);
    await updateTask(updatedTask);
  }

  /// Update task category
  Future<void> updateTaskCategory(String taskId, TaskCategory category) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final updatedTask = task.copyWith(category: category);
    await updateTask(updatedTask);
  }

  /// Add tag to task
  Future<void> addTagToTask(String taskId, String tag) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final updatedTags = List<String>.from(task.tags)..add(tag);
    final updatedTask = task.copyWith(tags: updatedTags);
    await updateTask(updatedTask);
  }

  /// Remove tag from task
  Future<void> removeTagFromTask(String taskId, String tag) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final updatedTags = List<String>.from(task.tags)..remove(tag);
    final updatedTask = task.copyWith(tags: updatedTags);
    await updateTask(updatedTask);
  }

  /// Set task due date
  Future<void> setTaskDueDate(String taskId, DateTime? dueDate) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final updatedTask = task.copyWith(dueDate: dueDate);
    await updateTask(updatedTask);
  }

  /// Update task estimated time
  Future<void> updateTaskEstimatedTime(String taskId, int minutes) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final updatedTask = task.copyWith(estimatedMinutes: minutes);
    await updateTask(updatedTask);
  }

  /// Update task actual time
  Future<void> updateTaskActualTime(String taskId, int minutes) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final updatedTask = task.copyWith(actualMinutes: minutes);
    await updateTask(updatedTask);
  }

  /// Clear all completed tasks
  Future<void> clearCompletedTasks() async {
    _tasks.removeWhere((task) => task.isCompleted);
    await _saveTasks();
  }

  /// Clear all cancelled tasks
  Future<void> clearCancelledTasks() async {
    _tasks.removeWhere((task) => task.isCancelled);
    await _saveTasks();
  }

  /// Clear all tasks
  Future<void> clearAllTasks() async {
    _tasks.clear();
    await _saveTasks();
  }

  /// Export tasks to JSON
  String exportTasks() {
    final tasksJson = _tasks.map((task) => task.toJson()).toList();
    return jsonEncode(tasksJson);
  }

  /// Import tasks from JSON
  Future<void> importTasks(String jsonString) async {
    try {
      final List<dynamic> tasksJson = jsonDecode(jsonString);
      final importedTasks =
          tasksJson
              .map((json) => Task.fromJson(json as Map<String, dynamic>))
              .toList();

      _tasks.addAll(importedTasks);
      await _saveTasks();
    } catch (e) {
      throw Exception('Failed to import tasks: $e');
    }
  }

  /// Load tasks from SharedPreferences
  Future<void> _loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = prefs.getString(_tasksKey);

      if (tasksJson != null) {
        final List<dynamic> tasksList = jsonDecode(tasksJson);
        _tasks =
            tasksList
                .map((json) => Task.fromJson(json as Map<String, dynamic>))
                .toList();
      }
    } catch (e) {
      print('Error loading tasks: $e');
      _tasks = [];
    }
  }

  /// Save tasks to SharedPreferences
  Future<void> _saveTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = jsonEncode(
        _tasks.map((task) => task.toJson()).toList(),
      );
      await prefs.setString(_tasksKey, tasksJson);
    } catch (e) {
      print('Error saving tasks: $e');
    }
  }

  /// Get app settings
  Future<Map<String, dynamic>> getSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = prefs.getString(_settingsKey);

      if (settingsJson != null) {
        return jsonDecode(settingsJson) as Map<String, dynamic>;
      }
    } catch (e) {
      print('Error loading settings: $e');
    }

    return {};
  }

  /// Save app settings
  Future<void> saveSettings(Map<String, dynamic> settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = jsonEncode(settings);
      await prefs.setString(_settingsKey, settingsJson);
    } catch (e) {
      print('Error saving settings: $e');
    }
  }

  /// Get task by ID
  Task? getTaskById(String id) {
    try {
      return _tasks.firstWhere((task) => task.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get tasks created in date range
  List<Task> getTasksInDateRange(DateTime start, DateTime end) {
    return _tasks.where((task) {
      return task.createdAt.isAfter(start) && task.createdAt.isBefore(end);
    }).toList();
  }

  /// Get tasks completed in date range
  List<Task> getTasksCompletedInDateRange(DateTime start, DateTime end) {
    return _tasks.where((task) {
      if (task.completedAt == null) return false;
      return task.completedAt!.isAfter(start) &&
          task.completedAt!.isBefore(end);
    }).toList();
  }

  /// Get productivity score (0-100)
  double get productivityScore {
    if (_tasks.isEmpty) return 0.0;

    final completedCount = completedTasks.length;
    final overdueCount = overdueTasks.length;
    final totalCount = _tasks.length;

    // Base score from completion rate
    double score = (completedCount / totalCount) * 100;

    // Penalty for overdue tasks
    if (overdueCount > 0) {
      score -= (overdueCount / totalCount) * 20;
    }

    // Bonus for recent completions
    final recentCompletions =
        completedTasks.where((task) {
          if (task.completedAt == null) return false;
          return DateTime.now().difference(task.completedAt!).inDays <= 7;
        }).length;

    if (recentCompletions > 0) {
      score += (recentCompletions / totalCount) * 10;
    }

    return score.clamp(0.0, 100.0);
  }
}
