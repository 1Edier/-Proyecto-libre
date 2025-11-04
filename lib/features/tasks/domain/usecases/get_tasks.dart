// get_tasks.dart
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Caso de uso: Obtener todas las tareas
class GetTasks {
  final TaskRepository repository;

  GetTasks(this.repository);

  Future<List<Task>> call() async {
    final tasks = await repository.getTasks();
    // Ordenar por prioridad y fecha
    tasks.sort((a, b) {
      if (a.status == TaskStatus.completed && b.status != TaskStatus.completed) {
        return 1;
      }
      if (a.status != TaskStatus.completed && b.status == TaskStatus.completed) {
        return -1;
      }

      final priorityComparison = b.priority.value.compareTo(a.priority.value);
      if (priorityComparison != 0) return priorityComparison;

      if (a.dueDate != null && b.dueDate != null) {
        return a.dueDate!.compareTo(b.dueDate!);
      }
      if (a.dueDate != null) return -1;
      if (b.dueDate != null) return 1;

      return b.createdAt.compareTo(a.createdAt);
    });

    return tasks;
  }
}