// Private Project for GitHub Portfolio
// Task Manager Flutter Application - Task List Screen
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import '../widgets/task_card.dart';
import '../widgets/task_filter_bottom_sheet.dart';
import '../widgets/task_search_bar.dart';
import 'add_task_screen.dart';
import 'task_detail_screen.dart';
import 'task_statistics_screen.dart';

/// Main screen displaying the list of tasks
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen>
    with TickerProviderStateMixin {
  final TaskService _taskService = TaskService();
  final TextEditingController _searchController = TextEditingController();
  
  late AnimationController _fabAnimationController;
  late AnimationController _listAnimationController;
  late Animation<double> _fabAnimation;
  late Animation<double> _listAnimation;

  List<Task> _filteredTasks = [];
  TaskStatus? _statusFilter;
  TaskCategory? _categoryFilter;
  TaskPriority? _priorityFilter;
  String _searchQuery = '';
  bool _showCompletedTasks = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadTasks();
  }

  void _initializeAnimations() {
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _listAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fabAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.elasticOut,
    ));

    _listAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _listAnimationController,
      curve: Curves.easeOutCubic,
    ));

    _fabAnimationController.forward();
    _listAnimationController.forward();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    _listAnimationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    
    await _taskService.initialize();
    _applyFilters();
    
    setState(() => _isLoading = false);
  }

  void _applyFilters() {
    List<Task> tasks = _taskService.tasks;

    // Apply status filter
    if (_statusFilter != null) {
      tasks = tasks.where((task) => task.status == _statusFilter).toList();
    }

    // Apply category filter
    if (_categoryFilter != null) {
      tasks = tasks.where((task) => task.category == _categoryFilter).toList();
    }

    // Apply priority filter
    if (_priorityFilter != null) {
      tasks = tasks.where((task) => task.priority == _priorityFilter).toList();
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      tasks = _taskService.searchTasks(_searchQuery);
    }

    // Filter out completed tasks if not showing them
    if (!_showCompletedTasks) {
      tasks = tasks.where((task) => !task.isCompleted).toList();
    }

    // Sort tasks by priority and due date
    tasks.sort((a, b) {
      // First sort by status (pending first, then in progress, then completed)
      final statusOrder = {
        TaskStatus.pending: 0,
        TaskStatus.inProgress: 1,
        TaskStatus.completed: 2,
        TaskStatus.cancelled: 3,
      };
      
      final statusComparison = statusOrder[a.status]!.compareTo(statusOrder[b.status]!);
      if (statusComparison != 0) return statusComparison;

      // Then sort by priority (urgent first)
      final priorityComparison = b.priority.index.compareTo(a.priority.index);
      if (priorityComparison != 0) return priorityComparison;

      // Then sort by due date (earliest first)
      if (a.dueDate != null && b.dueDate != null) {
        return a.dueDate!.compareTo(b.dueDate!);
      } else if (a.dueDate != null) {
        return -1;
      } else if (b.dueDate != null) {
        return 1;
      }

      // Finally sort by creation date (newest first)
      return b.createdAt.compareTo(a.createdAt);
    });

    setState(() {
      _filteredTasks = tasks;
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _applyFilters();
  }

  void _onFilterChanged({
    TaskStatus? status,
    TaskCategory? category,
    TaskPriority? priority,
    bool? showCompleted,
  }) {
    setState(() {
      _statusFilter = status;
      _categoryFilter = category;
      _priorityFilter = priority;
      if (showCompleted != null) {
        _showCompletedTasks = showCompleted;
      }
    });
    _applyFilters();
  }

  void _clearFilters() {
    setState(() {
      _statusFilter = null;
      _categoryFilter = null;
      _priorityFilter = null;
      _searchQuery = '';
      _showCompletedTasks = true;
    });
    _searchController.clear();
    _applyFilters();
  }

  Future<void> _refreshTasks() async {
    await _loadTasks();
  }

  void _navigateToAddTask() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AddTaskScreen(),
      ),
    ).then((_) => _refreshTasks());
  }

  void _navigateToTaskDetail(Task task) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TaskDetailScreen(task: task),
      ),
    ).then((_) => _refreshTasks());
  }

  void _navigateToStatistics() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const TaskStatisticsScreen(),
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskFilterBottomSheet(
        currentStatus: _statusFilter,
        currentCategory: _categoryFilter,
        currentPriority: _priorityFilter,
        showCompleted: _showCompletedTasks,
        onFilterChanged: _onFilterChanged,
        onClearFilters: _clearFilters,
      ),
    );
  }

  void _showTaskOptions(Task task) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Task'),
              onTap: () {
                Navigator.pop(context);
                _navigateToTaskDetail(task);
              },
            ),
            if (!task.isCompleted)
              ListTile(
                leading: const Icon(Icons.check),
                title: const Text('Mark as Complete'),
                onTap: () {
                  Navigator.pop(context);
                  _taskService.completeTask(task.id);
                  _refreshTasks();
                  _showSnackBar('Task marked as complete!');
                },
              ),
            if (task.isPending)
              ListTile(
                leading: const Icon(Icons.play_arrow),
                title: const Text('Start Task'),
                onTap: () {
                  Navigator.pop(context);
                  _taskService.startTask(task.id);
                  _refreshTasks();
                  _showSnackBar('Task started!');
                },
              ),
            if (task.isInProgress)
              ListTile(
                leading: const Icon(Icons.pause),
                title: const Text('Pause Task'),
                onTap: () {
                  Navigator.pop(context);
                  _taskService.toggleTaskStatus(task.id);
                  _refreshTasks();
                  _showSnackBar('Task paused!');
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Task', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(task);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _taskService.deleteTask(task.id);
              _refreshTasks();
              _showSnackBar('Task deleted!');
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty ? 'No tasks found' : 'No tasks yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty 
                ? 'Try adjusting your search or filters'
                : 'Tap the + button to create your first task',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          if (_searchQuery.isEmpty) ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _navigateToAddTask,
              icon: const Icon(Icons.add),
              label: const Text('Create Task'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTaskList() {
    if (_filteredTasks.isEmpty) {
      return _buildEmptyState();
    }

    return AnimatedBuilder(
      animation: _listAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _listAnimation.value,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _filteredTasks.length,
            itemBuilder: (context, index) {
              final task = _filteredTasks[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TaskCard(
                  task: task,
                  onTap: () => _navigateToTaskDetail(task),
                  onLongPress: () => _showTaskOptions(task),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildFilterChips() {
    final hasActiveFilters = _statusFilter != null || 
                            _categoryFilter != null || 
                            _priorityFilter != null ||
                            !_showCompletedTasks;

    if (!hasActiveFilters) return const SizedBox.shrink();

    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          if (_statusFilter != null)
            Chip(
              label: Text(_statusFilter!.name.toUpperCase()),
              onDeleted: () => _onFilterChanged(status: null),
              deleteIcon: const Icon(Icons.close, size: 18),
            ),
          if (_categoryFilter != null)
            Chip(
              label: Text(_categoryFilter!.name.toUpperCase()),
              onDeleted: () => _onFilterChanged(category: null),
              deleteIcon: const Icon(Icons.close, size: 18),
            ),
          if (_priorityFilter != null)
            Chip(
              label: Text(_priorityFilter!.name.toUpperCase()),
              onDeleted: () => _onFilterChanged(priority: null),
              deleteIcon: const Icon(Icons.close, size: 18),
            ),
          if (!_showCompletedTasks)
            Chip(
              label: const Text('HIDE COMPLETED'),
              onDeleted: () => _onFilterChanged(showCompleted: true),
              deleteIcon: const Icon(Icons.close, size: 18),
            ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: _clearFilters,
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('My Tasks'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: _navigateToStatistics,
            tooltip: 'Statistics',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterBottomSheet,
            tooltip: 'Filter Tasks',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Column(
            children: [
              TaskSearchBar(
                controller: _searchController,
                onChanged: _onSearchChanged,
              ),
              _buildFilterChips(),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refreshTasks,
              child: _buildTaskList(),
            ),
      floatingActionButton: AnimatedBuilder(
        animation: _fabAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _fabAnimation.value,
            child: FloatingActionButton.extended(
              onPressed: _navigateToAddTask,
              icon: const Icon(Icons.add),
              label: const Text('Add Task'),
              backgroundColor: Theme.of(context).primaryColor,
            ),
          );
        },
      ),
    );
  }
}
