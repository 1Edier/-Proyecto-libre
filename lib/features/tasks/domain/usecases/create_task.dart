// create_task.dart
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Caso de uso: Crear una nueva tarea
class CreateTask {
  final TaskRepository repository;

  CreateTask(this.repository);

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

    return await repository.createTask(task);
  }
}