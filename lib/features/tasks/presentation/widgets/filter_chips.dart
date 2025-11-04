import 'package:flutter/material.dart';
import '../../domain/entities/task.dart';

/// Widget de chips de filtro para tareas
class FilterChips extends StatelessWidget {
  final TaskStatus? selectedStatus;
  final Category? selectedCategory;
  final ValueChanged<TaskStatus?> onStatusChanged;
  final ValueChanged<Category?> onCategoryChanged;
  final VoidCallback onClearFilters;

  const FilterChips({
    super.key,
    required this.selectedStatus,
    required this.selectedCategory,
    required this.onStatusChanged,
    required this.onCategoryChanged,
    required this.onClearFilters,
  });

  bool get hasFilters => selectedStatus != null || selectedCategory != null;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Filtros',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const Spacer(),
              if (hasFilters)
                TextButton.icon(
                  onPressed: onClearFilters,
                  icon: const Icon(Icons.clear, size: 16),
                  label: const Text('Limpiar'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Filtros por estado
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Todos'),
                  selected: selectedStatus == null,
                  onSelected: (_) => onStatusChanged(null),
                ),
                const SizedBox(width: 8),
                ...TaskStatus.values.map((status) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      avatar: Icon(
                        _getStatusIcon(status),
                        size: 18,
                      ),
                      label: Text(status.label),
                      selected: selectedStatus == status,
                      onSelected: (selected) {
                        onStatusChanged(selected ? status : null);
                      },
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Filtros por categoría
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: Category.values.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: Text(
                      category.icon,
                      style: const TextStyle(fontSize: 16),
                    ),
                    label: Text(category.label),
                    selected: selectedCategory == category,
                    onSelected: (selected) {
                      onCategoryChanged(selected ? category : null);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return Icons.pending_outlined;
      case TaskStatus.inProgress:
        return Icons.play_circle_outline;
      case TaskStatus.completed:
        return Icons.check_circle_outline;
    }
  }
}