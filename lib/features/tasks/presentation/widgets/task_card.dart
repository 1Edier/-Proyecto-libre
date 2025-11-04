import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/task.dart';

/// Widget reutilizable para mostrar una tarjeta de tarea
class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onStatusChanged;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onStatusChanged,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Checkbox, Título, Menú
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Checkbox para cambiar estado
                  Checkbox(
                    value: task.status == TaskStatus.completed,
                    onChanged: (_) => onStatusChanged(),
                  ),

                  // Título y categoría
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            decoration: task.status == TaskStatus.completed
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              task.category.icon,
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              task.category.label,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Menú de acciones
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline),
                            SizedBox(width: 8),
                            Text('Eliminar'),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'delete') onDelete();
                    },
                  ),
                ],
              ),

              // Descripción (si existe)
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  task.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              const SizedBox(height: 12),

              // Footer: Prioridad, Estado, Fecha
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  // Chip de prioridad
                  _PriorityChip(priority: task.priority),

                  // Chip de estado
                  _StatusChip(status: task.status),

                  // Chip de fecha límite
                  if (task.dueDate != null)
                    _DueDateChip(
                      dueDate: task.dueDate!,
                      isOverdue: task.isOverdue,
                      isDueToday: task.isDueToday,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chip de prioridad con colores
class _PriorityChip extends StatelessWidget {
  final Priority priority;

  const _PriorityChip({required this.priority});

  Color _getPriorityColor(BuildContext context) {
    switch (priority) {
      case Priority.high:
        return Colors.red.shade100;
      case Priority.medium:
        return Colors.orange.shade100;
      case Priority.low:
        return Colors.green.shade100;
    }
  }

  Color _getPriorityTextColor(BuildContext context) {
    switch (priority) {
      case Priority.high:
        return Colors.red.shade900;
      case Priority.medium:
        return Colors.orange.shade900;
      case Priority.low:
        return Colors.green.shade900;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(priority.label),
      backgroundColor: _getPriorityColor(context),
      labelStyle: TextStyle(
        color: _getPriorityTextColor(context),
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
    );
  }
}

/// Chip de estado
class _StatusChip extends StatelessWidget {
  final TaskStatus status;

  const _StatusChip({required this.status});

  IconData _getStatusIcon() {
    switch (status) {
      case TaskStatus.pending:
        return Icons.pending_outlined;
      case TaskStatus.inProgress:
        return Icons.play_circle_outline;
      case TaskStatus.completed:
        return Icons.check_circle_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(
        _getStatusIcon(),
        size: 16,
      ),
      label: Text(status.label),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
    );
  }
}

/// Chip de fecha límite
class _DueDateChip extends StatelessWidget {
  final DateTime dueDate;
  final bool isOverdue;
  final bool isDueToday;

  const _DueDateChip({
    required this.dueDate,
    required this.isOverdue,
    required this.isDueToday,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM', 'es');

    Color backgroundColor = Theme.of(context).colorScheme.secondaryContainer;
    Color textColor = Theme.of(context).colorScheme.onSecondaryContainer;

    if (isOverdue) {
      backgroundColor = Colors.red.shade100;
      textColor = Colors.red.shade900;
    } else if (isDueToday) {
      backgroundColor = Colors.amber.shade100;
      textColor = Colors.amber.shade900;
    }

    return Chip(
      avatar: Icon(
        Icons.calendar_today,
        size: 16,
        color: textColor,
      ),
      label: Text(dateFormat.format(dueDate)),
      backgroundColor: backgroundColor,
      labelStyle: TextStyle(
        color: textColor,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
    );
  }
}