import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_datasource.dart';
import '../models/task_model.dart';

/// Implementación concreta del repositorio de tareas
class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDatasource datasource;

  TaskRepositoryImpl(this.datasource);

  @override
  Future<List<Task>> getTasks() async {
    try {
      final taskModels = await datasource.getTasks();
      return taskModels.map((model) => model.toEntity()).toList();
    } catch (e) {
      throw Exception('Error al obtener tareas: $e');
    }
  }

  @override
  Future<Task?> getTaskById(String id) async {
    try {
      final taskModel = await datasource.getTaskById(id);
      return taskModel?.toEntity();
    } catch (e) {
      throw Exception('Error al obtener tarea: $e');
    }
  }

  @override
  Future<Task> createTask(Task task) async {
    try {
      final taskModel = TaskModel.fromEntity(task);
      final createdModel = await datasource.insertTask(taskModel);
      return createdModel.toEntity();
    } catch (e) {
      throw Exception('Error al crear tarea: $e');
    }
  }

  @override
  Future<Task> updateTask(Task task) async {
    try {
      final taskModel = TaskModel.fromEntity(task);
      final updatedModel = await datasource.updateTask(taskModel);
      return updatedModel.toEntity();
    } catch (e) {
      throw Exception('Error al actualizar tarea: $e');
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      await datasource.deleteTask(id);
    } catch (e) {
      throw Exception('Error al eliminar tarea: $e');
    }
  }

  @override
  Future<List<Task>> getTasksByStatus(TaskStatus status) async {
    try {
      final taskModels = await datasource.getTasksByStatus(status);
      return taskModels.map((model) => model.toEntity()).toList();
    } catch (e) {
      throw Exception('Error al filtrar tareas por estado: $e');
    }
  }

  @override
  Future<List<Task>> getTasksByCategory(Category category) async {
    try {
      final taskModels = await datasource.getTasksByCategory(category);
      return taskModels.map((model) => model.toEntity()).toList();
    } catch (e) {
      throw Exception('Error al filtrar tareas por categoría: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> getStatistics() async {
    try {
      return await datasource.getStatistics();
    } catch (e) {
      throw Exception('Error al obtener estadísticas: $e');
    }
  }
}