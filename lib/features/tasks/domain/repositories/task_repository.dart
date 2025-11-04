import '../entities/task.dart';

/// Contrato del repositorio de tareas
/// Define los métodos que deben implementarse en la capa de datos
abstract class TaskRepository {
  /// Obtiene todas las tareas no eliminadas
  Future<List<Task>> getTasks();

  /// Obtiene una tarea por su ID
  Future<Task?> getTaskById(String id);

  /// Crea una nueva tarea
  Future<Task> createTask(Task task);

  /// Actualiza una tarea existente
  Future<Task> updateTask(Task task);

  /// Elimina una tarea (soft delete)
  Future<void> deleteTask(String id);

  /// Obtiene tareas filtradas por estado
  Future<List<Task>> getTasksByStatus(TaskStatus status);

  /// Obtiene tareas filtradas por categoría
  Future<List<Task>> getTasksByCategory(Category category);

  /// Obtiene estadísticas de tareas
  Future<Map<String, dynamic>> getStatistics();
}