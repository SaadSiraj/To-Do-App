// Private Project for GitHub Portfolio
// Task Manager Flutter Application - Task Card Widget
import 'package:flutter/material.dart';
import '../models/task.dart';

/// Widget for displaying a task in a card format
class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const TaskCard({super.key, required this.task, this.onTap, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side:
            task.isOverdue
                ? const BorderSide(color: Colors.red, width: 2)
                : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 8),
              _buildTitle(context),
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                _buildDescription(context),
              ],
              const SizedBox(height: 12),
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        _buildPriorityIndicator(),
        const SizedBox(width: 8),
        _buildCategoryChip(context),
        const Spacer(),
        _buildStatusChip(context),
        if (task.isOverdue) ...[
          const SizedBox(width: 8),
          _buildOverdueIndicator(),
        ],
      ],
    );
  }

  Widget _buildPriorityIndicator() {
    return Container(
      width: 4,
      height: 24,
      decoration: BoxDecoration(
        color: task.priorityColor,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildCategoryChip(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color:
            task.categoryIcon == Icons.work
                ? Colors.blue.withOpacity(0.1)
                : task.categoryIcon == Icons.person
                ? Colors.green.withOpacity(0.1)
                : task.categoryIcon == Icons.favorite
                ? Colors.red.withOpacity(0.1)
                : task.categoryIcon == Icons.school
                ? Colors.purple.withOpacity(0.1)
                : task.categoryIcon == Icons.shopping_cart
                ? Colors.orange.withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            task.categoryIcon,
            size: 14,
            color:
                task.categoryIcon == Icons.work
                    ? Colors.blue
                    : task.categoryIcon == Icons.person
                    ? Colors.green
                    : task.categoryIcon == Icons.favorite
                    ? Colors.red
                    : task.categoryIcon == Icons.school
                    ? Colors.purple
                    : task.categoryIcon == Icons.shopping_cart
                    ? Colors.orange
                    : Colors.grey,
          ),
          const SizedBox(width: 4),
          Text(
            task.category.name.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color:
                  task.categoryIcon == Icons.work
                      ? Colors.blue
                      : task.categoryIcon == Icons.person
                      ? Colors.green
                      : task.categoryIcon == Icons.favorite
                      ? Colors.red
                      : task.categoryIcon == Icons.school
                      ? Colors.purple
                      : task.categoryIcon == Icons.shopping_cart
                      ? Colors.orange
                      : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (task.status) {
      case TaskStatus.pending:
        statusColor = Colors.grey;
        statusText = 'PENDING';
        statusIcon = Icons.schedule;
        break;
      case TaskStatus.inProgress:
        statusColor = Colors.blue;
        statusText = 'IN PROGRESS';
        statusIcon = Icons.play_arrow;
        break;
      case TaskStatus.completed:
        statusColor = Colors.green;
        statusText = 'COMPLETED';
        statusIcon = Icons.check_circle;
        break;
      case TaskStatus.cancelled:
        statusColor = Colors.red;
        statusText = 'CANCELLED';
        statusIcon = Icons.cancel;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon, size: 14, color: statusColor),
          const SizedBox(width: 4),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: statusColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverdueIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'OVERDUE',
        style: TextStyle(
          color: Colors.white,
          fontSize: 8,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      task.title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        decoration: task.isCompleted ? TextDecoration.lineThrough : null,
        color: task.isCompleted ? Colors.grey[600] : null,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildDescription(BuildContext context) {
    return Text(
      task.description,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Colors.grey[600],
        decoration: task.isCompleted ? TextDecoration.lineThrough : null,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      children: [
        if (task.dueDate != null) ...[
          Icon(
            Icons.schedule,
            size: 16,
            color: task.isOverdue ? Colors.red : Colors.grey[600],
          ),
          const SizedBox(width: 4),
          Text(
            task.formattedDueDate,
            style: TextStyle(
              fontSize: 12,
              color: task.isOverdue ? Colors.red : Colors.grey[600],
              fontWeight: task.isOverdue ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          const SizedBox(width: 16),
        ],
        if (task.tags.isNotEmpty) ...[
          Icon(Icons.tag, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children:
                    task.tags.take(3).map((tag) {
                      return Container(
                        margin: const EdgeInsets.only(right: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[700],
                          ),
                        ),
                      );
                    }).toList(),
              ),
            ),
          ),
        ],
        const Spacer(),
        if (task.estimatedMinutes > 0) ...[
          Icon(Icons.timer, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            '${task.estimatedMinutes}m',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ],
    );
  }
}
