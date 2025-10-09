// Private Project for GitHub Portfolio
// Task Manager Flutter Application - Task Filter Bottom Sheet Widget
import 'package:flutter/material.dart';
import '../models/task.dart';

/// Bottom sheet for filtering tasks
class TaskFilterBottomSheet extends StatefulWidget {
  final TaskStatus? currentStatus;
  final TaskCategory? currentCategory;
  final TaskPriority? currentPriority;
  final bool showCompleted;
  final Function({
    TaskStatus? status,
    TaskCategory? category,
    TaskPriority? priority,
    bool? showCompleted,
  }) onFilterChanged;
  final VoidCallback onClearFilters;

  const TaskFilterBottomSheet({
    super.key,
    this.currentStatus,
    this.currentCategory,
    this.currentPriority,
    required this.showCompleted,
    required this.onFilterChanged,
    required this.onClearFilters,
  });

  @override
  State<TaskFilterBottomSheet> createState() => _TaskFilterBottomSheetState();
}

class _TaskFilterBottomSheetState extends State<TaskFilterBottomSheet>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  TaskStatus? _selectedStatus;
  TaskCategory? _selectedCategory;
  TaskPriority? _selectedPriority;
  bool _showCompleted = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _selectedStatus = widget.currentStatus;
    _selectedCategory = widget.currentCategory;
    _selectedPriority = widget.currentPriority;
    _showCompleted = widget.showCompleted;

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    widget.onFilterChanged(
      status: _selectedStatus,
      category: _selectedCategory,
      priority: _selectedPriority,
      showCompleted: _showCompleted,
    );
    Navigator.pop(context);
  }

  void _clearFilters() {
    setState(() {
      _selectedStatus = null;
      _selectedCategory = null;
      _selectedPriority = null;
      _showCompleted = true;
    });
    widget.onClearFilters();
    Navigator.pop(context);
  }

  Widget _buildFilterSection({
    required String title,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 12),
        child,
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildStatusFilter() {
    return _buildFilterSection(
      title: 'Status',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _buildFilterChip(
            label: 'All',
            isSelected: _selectedStatus == null,
            onTap: () => setState(() => _selectedStatus = null),
          ),
          ...TaskStatus.values.map((status) {
            return _buildFilterChip(
              label: status.name.toUpperCase(),
              isSelected: _selectedStatus == status,
              onTap: () => setState(() => _selectedStatus = status),
              color: _getStatusColor(status),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return _buildFilterSection(
      title: 'Category',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _buildFilterChip(
            label: 'All',
            isSelected: _selectedCategory == null,
            onTap: () => setState(() => _selectedCategory = null),
          ),
          ...TaskCategory.values.map((category) {
            return _buildFilterChip(
              label: category.name.toUpperCase(),
              isSelected: _selectedCategory == category,
              onTap: () => setState(() => _selectedCategory = category),
              icon: _getCategoryIcon(category),
              color: _getCategoryColor(category),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPriorityFilter() {
    return _buildFilterSection(
      title: 'Priority',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _buildFilterChip(
            label: 'All',
            isSelected: _selectedPriority == null,
            onTap: () => setState(() => _selectedPriority = null),
          ),
          ...TaskPriority.values.map((priority) {
            return _buildFilterChip(
              label: priority.name.toUpperCase(),
              isSelected: _selectedPriority == priority,
              onTap: () => setState(() => _selectedPriority = priority),
              icon: _getPriorityIcon(priority),
              color: _getPriorityColor(priority),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    IconData? icon,
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected 
              ? (color ?? Theme.of(context).primaryColor)
              : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
          border: isSelected && color != null
              ? Border.all(color: color!, width: 2)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : color,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShowCompletedToggle() {
    return _buildFilterSection(
      title: 'Show Completed Tasks',
      child: SwitchListTile(
        value: _showCompleted,
        onChanged: (value) => setState(() => _showCompleted = value),
        title: const Text('Include completed tasks'),
        subtitle: Text(
          _showCompleted 
              ? 'Completed tasks will be shown'
              : 'Completed tasks will be hidden',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
        contentPadding: EdgeInsets.zero,
      ),
    );
  }

  Color _getStatusColor(TaskStatus status) {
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

  IconData _getCategoryIcon(TaskCategory category) {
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

  Color _getCategoryColor(TaskCategory category) {
    switch (category) {
      case TaskCategory.work:
        return Colors.blue;
      case TaskCategory.personal:
        return Colors.green;
      case TaskCategory.health:
        return Colors.red;
      case TaskCategory.education:
        return Colors.purple;
      case TaskCategory.shopping:
        return Colors.orange;
      case TaskCategory.other:
        return Colors.grey;
    }
  }

  IconData _getPriorityIcon(TaskPriority priority) {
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

  Color _getPriorityColor(TaskPriority priority) {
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

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Text(
                      'Filter Tasks',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _clearFilters,
                      child: const Text('Clear All'),
                    ),
                  ],
                ),
              ),
              
              // Filter options
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _buildStatusFilter(),
                      _buildCategoryFilter(),
                      _buildPriorityFilter(),
                      _buildShowCompletedToggle(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              
              // Apply button
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _applyFilters,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Apply Filters'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
