// get_tasks_by_status.dart
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Caso de uso: Obtener tareas filtradas por estado
class GetTasksByStatus {
  final TaskRepository repository;

  GetTasksByStatus(this.repository);

  Future<List<Task>> call(TaskStatus status) async {
    return await repository.getTasksByStatus(status);
  }
}