// update_task.dart
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Caso de uso: Actualizar una tarea existente
class UpdateTask {
  final TaskRepository repository;

  UpdateTask(this.repository);

  Future<Task> call(Task task) async {
    // Validación de reglas de negocio
    if (task.title.trim().isEmpty) {
      throw Exception('El título no puede estar vacío');
    }

    if (task.title.length > 100) {
      throw Exception('El título no puede exceder 100 caracteres');
    }

    if (task.description.length > 500) {
      throw Exception('La descripción no puede exceder 500 caracteres');
    }

    // Verificar que la tarea existe
    final existingTask = await repository.getTaskById(task.id);
    if (existingTask == null) {
      throw Exception('La tarea no existe');
    }

    return await repository.updateTask(task);
  }
}