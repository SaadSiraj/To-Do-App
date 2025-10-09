// Private Project for GitHub Portfolio
// Task Manager Flutter Application - Task Model
import 'package:flutter/material.dart';

/// Task priority levels
enum TaskPriority {
  low,
  medium,
  high,
  urgent,
}

/// Task status
enum TaskStatus {
  pending,
  inProgress,
  completed,
  cancelled,
}

/// Task category
enum TaskCategory {
  work,
  personal,
  health,
  education,
  shopping,
  other,
}

/// Task model representing a single task
class Task {
  final String id;
  final String title;
  final String description;
  final TaskPriority priority;
  final TaskStatus status;
  final TaskCategory category;
  final DateTime createdAt;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final List<String> tags;
  final int estimatedMinutes;
  final int actualMinutes;

  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.category,
    required this.createdAt,
    this.dueDate,
    this.completedAt,
    this.tags = const [],
    this.estimatedMinutes = 0,
    this.actualMinutes = 0,
  });

  /// Create a copy of this task with updated fields
  Task copyWith({
    String? id,
    String? title,
    String? description,
    TaskPriority? priority,
    TaskStatus? status,
    TaskCategory? category,
    DateTime? createdAt,
    DateTime? dueDate,
    DateTime? completedAt,
    List<String>? tags,
    int? estimatedMinutes,
    int? actualMinutes,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      completedAt: completedAt ?? this.completedAt,
      tags: tags ?? this.tags,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      actualMinutes: actualMinutes ?? this.actualMinutes,
    );
  }

  /// Convert task to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'priority': priority.index,
      'status': status.index,
      'category': category.index,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'dueDate': dueDate?.millisecondsSinceEpoch,
      'completedAt': completedAt?.millisecondsSinceEpoch,
      'tags': tags,
      'estimatedMinutes': estimatedMinutes,
      'actualMinutes': actualMinutes,
    };
  }

  /// Create task from JSON
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      priority: TaskPriority.values[json['priority'] as int],
      status: TaskStatus.values[json['status'] as int],
      category: TaskCategory.values[json['category'] as int],
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
      dueDate: json['dueDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['dueDate'] as int)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['completedAt'] as int)
          : null,
      tags: List<String>.from(json['tags'] as List),
      estimatedMinutes: json['estimatedMinutes'] as int,
      actualMinutes: json['actualMinutes'] as int,
    );
  }

  /// Get priority color
  Color get priorityColor {
    switch (priority) {
      case TaskPriority.low:
        return Colors.green;
      case TaskPriority.medium:
        return Colors.blue;
      case TaskPriority.high:
        return Colors.orange;
      case TaskPriority.urgent:
        return Colors.red;
    }
  }

  /// Get priority icon
  IconData get priorityIcon {
    switch (priority) {
      case TaskPriority.low:
        return Icons.keyboard_arrow_down;
      case TaskPriority.medium:
        return Icons.remove;
      case TaskPriority.high:
        return Icons.keyboard_arrow_up;
      case TaskPriority.urgent:
        return Icons.priority_high;
    }
  }

  /// Get status color
  Color get statusColor {
    switch (status) {
      case TaskStatus.pending:
        return Colors.grey;
      case TaskStatus.inProgress:
        return Colors.blue;
      case TaskStatus.completed:
        return Colors.green;
      case TaskStatus.cancelled:
        return Colors.red;
    }
  }

  /// Get category icon
  IconData get categoryIcon {
    switch (category) {
      case TaskCategory.work:
        return Icons.work;
      case TaskCategory.personal:
        return Icons.person;
      case TaskCategory.health:
        return Icons.favorite;
      case TaskCategory.education:
        return Icons.school;
      case TaskCategory.shopping:
        return Icons.shopping_cart;
      case TaskCategory.other:
        return Icons.category;
    }
  }

  /// Check if task is overdue
  bool get isOverdue {
    if (dueDate == null || status == TaskStatus.completed) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  /// Get days until due date
  int? get daysUntilDue {
    if (dueDate == null) return null;
    return dueDate!.difference(DateTime.now()).inDays;
  }

  /// Get formatted due date string
  String get formattedDueDate {
    if (dueDate == null) return 'No due date';
    
    final now = DateTime.now();
    final difference = dueDate!.difference(now);
    
    if (difference.inDays == 0) {
      return 'Due today';
    } else if (difference.inDays == 1) {
      return 'Due tomorrow';
    } else if (difference.inDays > 1) {
      return 'Due in ${difference.inDays} days';
    } else {
      return 'Overdue by ${-difference.inDays} days';
    }
  }

  /// Get formatted creation date
  String get formattedCreatedDate {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inDays == 0) {
      return 'Created today';
    } else if (difference.inDays == 1) {
      return 'Created yesterday';
    } else if (difference.inDays < 7) {
      return 'Created ${difference.inDays} days ago';
    } else {
      return 'Created on ${createdAt.day}/${createdAt.month}/${createdAt.year}';
    }
  }

  /// Get formatted completion date
  String? get formattedCompletedDate {
    if (completedAt == null) return null;
    
    final now = DateTime.now();
    final difference = now.difference(completedAt!);
    
    if (difference.inDays == 0) {
      return 'Completed today';
    } else if (difference.inDays == 1) {
      return 'Completed yesterday';
    } else if (difference.inDays < 7) {
      return 'Completed ${difference.inDays} days ago';
    } else {
      return 'Completed on ${completedAt!.day}/${completedAt!.month}/${completedAt!.year}';
    }
  }

  /// Get task progress percentage
  double get progressPercentage {
    if (status == TaskStatus.completed) return 1.0;
    if (status == TaskStatus.cancelled) return 0.0;
    if (status == TaskStatus.inProgress) return 0.5;
    return 0.0;
  }

  /// Check if task is completed
  bool get isCompleted => status == TaskStatus.completed;

  /// Check if task is in progress
  bool get isInProgress => status == TaskStatus.inProgress;

  /// Check if task is pending
  bool get isPending => status == TaskStatus.pending;

  /// Check if task is cancelled
  bool get isCancelled => status == TaskStatus.cancelled;

  /// Get task duration in minutes
  int get durationMinutes {
    if (completedAt == null) return 0;
    return completedAt!.difference(createdAt).inMinutes;
  }

  /// Get efficiency ratio (actual vs estimated time)
  double get efficiencyRatio {
    if (estimatedMinutes == 0) return 1.0;
    return actualMinutes / estimatedMinutes;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Task(id: $id, title: $title, status: $status, priority: $priority)';
  }
}
