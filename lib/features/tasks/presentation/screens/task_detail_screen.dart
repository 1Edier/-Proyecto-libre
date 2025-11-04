import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/task.dart';
import '../providers/task_provider.dart';

class TaskDetailScreen extends StatefulWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;

  Task? _task;
  bool _isEditing = false;
  bool _isLoading = false;

  late Priority _selectedPriority;
  late Category _selectedCategory;
  late TaskStatus _selectedStatus;
  DateTime? _selectedDueDate;

  @override
  void initState() {
    super.initState();
    _loadTask();
  }

  void _loadTask() {
    final provider = context.read<TaskProvider>();
    _task = provider.getTaskById(widget.taskId);

    if (_task != null) {
      _titleController = TextEditingController(text: _task!.title);
      _descriptionController = TextEditingController(text: _task!.description);
      _selectedPriority = _task!.priority;
      _selectedCategory = _task!.category;
      _selectedStatus = _task!.status;
      _selectedDueDate = _task!.dueDate;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_task == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tarea no encontrada')),
        body: const Center(
          child: Text('La tarea no existe'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Tarea' : 'Detalle de Tarea'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _isEditing = true),
            ),
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                setState(() => _isEditing = false);
                _loadTask();
              },
            ),
        ],
      ),
      body: _isEditing ? _buildEditForm() : _buildDetailView(),
    );
  }

  Widget _buildDetailView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título
          Text(
            _task!.title,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),

          // Categoría y prioridad
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: Text(_task!.category.icon),
                label: Text(_task!.category.label),
              ),
              Chip(
                label: Text(_task!.priority.label),
                backgroundColor: _getPriorityColor(_task!.priority),
              ),
              Chip(
                avatar: Icon(_getStatusIcon(_task!.status), size: 18),
                label: Text(_task!.status.label),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Descripción
          if (_task!.description.isNotEmpty) ...[
            Text(
              'Descripción',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _task!.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Fecha límite
          if (_task!.dueDate != null) ...[
            Text(
              'Fecha límite',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Card(
              color: _task!.isOverdue
                  ? Colors.red.shade50
                  : _task!.isDueToday
                  ? Colors.amber.shade50
                  : null,
              child: ListTile(
                leading: Icon(
                  Icons.calendar_today,
                  color: _task!.isOverdue
                      ? Colors.red
                      : _task!.isDueToday
                      ? Colors.amber.shade900
                      : null,
                ),
                title: Text(
                  DateFormat('EEEE, d MMMM yyyy', 'es').format(_task!.dueDate!),
                ),
                subtitle: _task!.isOverdue
                    ? const Text('¡Vencida!', style: TextStyle(color: Colors.red))
                    : _task!.isDueToday
                    ? const Text('Vence hoy', style: TextStyle(color: Colors.orange))
                    : null,
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Información adicional
          Text(
            'Información',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.access_time),
                  title: const Text('Creada'),
                  trailing: Text(
                    DateFormat('dd/MM/yyyy HH:mm').format(_task!.createdAt),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.update),
                  title: const Text('Última actualización'),
                  trailing: Text(
                    DateFormat('dd/MM/yyyy HH:mm').format(_task!.updatedAt),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Botón de cambiar estado
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _changeStatus(),
              icon: Icon(_getStatusIcon(_getNextStatus())),
              label: Text('Marcar como ${_getNextStatus().label}'),
            ),
          ),

          const SizedBox(height: 12),

          // Botón de eliminar
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _deleteTask(),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Eliminar tarea'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Título
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Título',
              prefixIcon: Icon(Icons.title),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'El título es requerido';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Descripción
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Descripción',
              prefixIcon: Icon(Icons.description),
              alignLabelWithHint: true,
            ),
            maxLines: 5,
          ),

          const SizedBox(height: 24),

          // Estado
          Text('Estado', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<TaskStatus>(
            segments: TaskStatus.values.map((status) {
              return ButtonSegment(
                value: status,
                label: Text(status.label),
                icon: Icon(_getStatusIcon(status)),
              );
            }).toList(),
            selected: {_selectedStatus},
            onSelectionChanged: (Set<TaskStatus> newSelection) {
              setState(() => _selectedStatus = newSelection.first);
            },
          ),

          const SizedBox(height: 24),

          // Categoría
          Text('Categoría', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: Category.values.map((category) {
              return ChoiceChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(category.icon),
                    const SizedBox(width: 4),
                    Text(category.label),
                  ],
                ),
                selected: _selectedCategory == category,
                onSelected: (selected) {
                  if (selected) {
                    setState(() => _selectedCategory = category);
                  }
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          // Prioridad
          Text('Prioridad', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<Priority>(
            segments: Priority.values.map((priority) {
              return ButtonSegment(
                value: priority,
                label: Text(priority.label),
              );
            }).toList(),
            selected: {_selectedPriority},
            onSelectionChanged: (Set<Priority> newSelection) {
              setState(() => _selectedPriority = newSelection.first);
            },
          ),

          const SizedBox(height: 24),

          // Fecha límite
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Fecha límite'),
              subtitle: _selectedDueDate != null
                  ? Text(DateFormat('EEEE, d MMMM yyyy', 'es').format(_selectedDueDate!))
                  : const Text('Sin fecha límite'),
              trailing: _selectedDueDate != null
                  ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  setState(() => _selectedDueDate = null);
                },
              )
                  : null,
              onTap: () => _selectDate(),
            ),
          ),

          const SizedBox(height: 32),

          // Botón guardar
          FilledButton(
            onPressed: _isLoading ? null : () => _saveChanges(),
            child: _isLoading
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Text('Guardar cambios'),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() => _selectedDueDate = picked);
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final updatedTask = _task!.copyWith(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      priority: _selectedPriority,
      category: _selectedCategory,
      status: _selectedStatus,
      dueDate: _selectedDueDate,
      clearDueDate: _selectedDueDate == null && _task!.dueDate != null,
    );

    final success = await context.read<TaskProvider>().editTask(updatedTask);

    if (success && mounted) {
      setState(() {
        _isLoading = false;
        _isEditing = false;
        _task = updatedTask;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tarea actualizada exitosamente')),
      );
    } else if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al actualizar la tarea'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _changeStatus() async {
    final success = await context.read<TaskProvider>().toggleTaskStatus(_task!);

    if (success && mounted) {
      setState(() {
        _task = context.read<TaskProvider>().getTaskById(widget.taskId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Estado actualizado a ${_task!.status.label}')),
      );
    }
  }

  Future<void> _deleteTask() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar tarea?'),
        content: const Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await context.read<TaskProvider>().removeTask(_task!.id);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tarea eliminada')),
        );
        context.pop();
      }
    }
  }

  TaskStatus _getNextStatus() {
    switch (_task!.status) {
      case TaskStatus.pending:
        return TaskStatus.inProgress;
      case TaskStatus.inProgress:
        return TaskStatus.completed;
      case TaskStatus.completed:
        return TaskStatus.pending;
    }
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

  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.high:
        return Colors.red.shade100;
      case Priority.medium:
        return Colors.orange.shade100;
      case Priority.low:
        return Colors.green.shade100;
    }
  }
}