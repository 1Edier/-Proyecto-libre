import 'package:flutter/material.dart';
import '../../domain/entities/task.dart';
import '../../domain/usecases/create_task.dart';
import '../../domain/usecases/delete_task.dart';
import '../../domain/usecases/get_tasks.dart';
import '../../domain/usecases/update_task.dart';

/// Provider para gestionar el estado de las tareas
class TaskProvider extends ChangeNotifier {
  final GetTasks getTasks;
  final CreateTask createTask;
  final UpdateTask updateTask;
  final DeleteTask deleteTask;

  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;
  TaskStatus? _filterStatus;
  Category? _filterCategory;
  String _searchQuery = '';

  TaskProvider({
    required this.getTasks,
    required this.createTask,
    required this.updateTask,
    required this.deleteTask,
  });

  // Getters
  List<Task> get tasks => _filteredTasks();
  List<Task> get allTasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  TaskStatus? get filterStatus => _filterStatus;
  Category? get filterCategory => _filterCategory;
  String get searchQuery => _searchQuery;

  // Estadísticas rápidas
  int get totalTasks => _tasks.length;
  int get completedTasks => _tasks.where((t) => t.status == TaskStatus.completed).length;
  int get pendingTasks => _tasks.where((t) => t.status == TaskStatus.pending).length;
  int get inProgressTasks => _tasks.where((t) => t.status == TaskStatus.inProgress).length;
  double get completionRate => totalTasks > 0 ? (completedTasks / totalTasks * 100) : 0;

  /// Obtiene las tareas filtradas
  List<Task> _filteredTasks() {
    var filtered = List<Task>.from(_tasks);

    // Filtro por estado
    if (_filterStatus != null) {
      filtered = filtered.where((task) => task.status == _filterStatus).toList();
    }

    // Filtro por categoría
    if (_filterCategory != null) {
      filtered = filtered.where((task) => task.category == _filterCategory).toList();
    }

    // Filtro por búsqueda
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((task) {
        final query = _searchQuery.toLowerCase();
        return task.title.toLowerCase().contains(query) ||
            task.description.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }

  /// Carga todas las tareas
  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await getTasks();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Error al cargar tareas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Crea una nueva tarea
  Future<bool> addTask(Task task) async {
    try {
      final newTask = await createTask(task);
      _tasks.insert(0, newTask);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al crear tarea: $e';
      notifyListeners();
      return false;
    }
  }

  /// Actualiza una tarea existente
  Future<bool> editTask(Task task) async {
    try {
      final updatedTask = await updateTask(task);
      final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
      if (index != -1) {
        _tasks[index] = updatedTask;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Error al actualizar tarea: $e';
      notifyListeners();
      return false;
    }
  }

  /// Cambia el estado de una tarea
  Future<bool> toggleTaskStatus(Task task) async {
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
    return await editTask(updatedTask);
  }

  /// Elimina una tarea
  Future<bool> removeTask(String taskId) async {
    try {
      await deleteTask(taskId);
      _tasks.removeWhere((task) => task.id == taskId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al eliminar tarea: $e';
      notifyListeners();
      return false;
    }
  }

  /// Obtiene una tarea por ID
  Task? getTaskById(String id) {
    try {
      return _tasks.firstWhere((task) => task.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Establece filtro por estado
  void setStatusFilter(TaskStatus? status) {
    _filterStatus = status;
    notifyListeners();
  }

  /// Establece filtro por categoría
  void setCategoryFilter(Category? category) {
    _filterCategory = category;
    notifyListeners();
  }

  /// Establece búsqueda
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Limpia todos los filtros
  void clearFilters() {
    _filterStatus = null;
    _filterCategory = null;
    _searchQuery = '';
    notifyListeners();
  }

  /// Limpia el mensaje de error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}