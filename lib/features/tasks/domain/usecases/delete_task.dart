
// delete_task.dart
import '../repositories/task_repository.dart';

/// Caso de uso: Eliminar una tarea
class DeleteTask {
  final TaskRepository repository;

  DeleteTask(this.repository);

  Future<void> call(String taskId) async {
    if (taskId.trim().isEmpty) {
      throw Exception('ID de tarea inválido');
    }

    final task = await repository.getTaskById(taskId);
    if (task == null) {
      throw Exception('La tarea no existe');
    }

    await repository.deleteTask(taskId);
  }
}
