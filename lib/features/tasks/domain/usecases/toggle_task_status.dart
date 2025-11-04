// toggle_task_status.dart
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Caso de uso: Cambiar el estado de una tarea
class ToggleTaskStatus {
  final TaskRepository repository;

  ToggleTaskStatus(this.repository);

  Future<Task> call(Task task) async {
    TaskStatus newStatus;

    switch (task.status) {
      case TaskStatus.pending:
        newStatus = TaskStatus.inProgress;
        break;
      case TaskStatus.inProgress:
        newStatus = TaskStatus.completed;
        break;
      case TaskStatus.completed:
        newStatus = TaskStatus.pending;
        break;
    }

    final updatedTask = task.copyWith(status: newStatus);
    return await repository.updateTask(updatedTask);
  }
}