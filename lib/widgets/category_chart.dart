// Private Project for GitHub Portfolio
// Task Manager Flutter Application - Category Chart Widget
import 'package:flutter/material.dart';
import '../models/task.dart';

/// Chart widget for displaying task category distribution
class CategoryChart extends StatelessWidget {
  final Map<String, int> statistics;

  const CategoryChart({super.key, required this.statistics});

  @override
  Widget build(BuildContext context) {
    final total = statistics['total'] ?? 0;
    if (total == 0) {
      return const SizedBox.shrink();
    }

    final categoryData = [
      {
        'category': TaskCategory.work,
        'count': statistics['category_work'] ?? 0,
        'color': Colors.blue,
        'icon': Icons.work,
      },
      {
        'category': TaskCategory.personal,
        'count': statistics['category_personal'] ?? 0,
        'color': Colors.green,
        'icon': Icons.person,
      },
      {
        'category': TaskCategory.health,
        'count': statistics['category_health'] ?? 0,
        'color': Colors.red,
        'icon': Icons.favorite,
      },
      {
        'category': TaskCategory.education,
        'count': statistics['category_education'] ?? 0,
        'color': Colors.purple,
        'icon': Icons.school,
      },
      {
        'category': TaskCategory.shopping,
        'count': statistics['category_shopping'] ?? 0,
        'color': Colors.orange,
        'icon': Icons.shopping_cart,
      },
      {
        'category': TaskCategory.other,
        'count': statistics['category_other'] ?? 0,
        'color': Colors.grey,
        'icon': Icons.category,
      },
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.category, color: Colors.blue, size: 24),
              const SizedBox(width: 8),
              Text(
                'Category Distribution',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children:
                categoryData.map((data) {
                  final count = data['count'] as int;
                  final percentage = total > 0 ? (count / total * 100) : 0.0;

                  return Container(
                    width: (MediaQuery.of(context).size.width - 80) / 2,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: (data['color'] as Color).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (data['color'] as Color).withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              data['icon'] as IconData,
                              color: data['color'] as Color,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                (data['category'] as TaskCategory).name
                                    .toUpperCase(),
                                style: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: data['color'] as Color,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$count tasks',
                          style: Theme.of(
                            context,
                          ).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${percentage.toStringAsFixed(1)}%',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: percentage / 100,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              data['color'] as Color,
                            ),
                            minHeight: 4,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }
}
