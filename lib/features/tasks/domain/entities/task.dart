import 'package:equatable/equatable.dart';

/// Prioridades disponibles para las tareas
enum Priority {
  low,
  medium,
  high;

  String get label {
    switch (this) {
      case Priority.low:
        return 'Baja';
      case Priority.medium:
        return 'Media';
      case Priority.high:
        return 'Alta';
    }
  }

  int get value {
    switch (this) {
      case Priority.low:
        return 1;
      case Priority.medium:
        return 2;
      case Priority.high:
        return 3;
    }
  }
}

/// Estados disponibles para las tareas
enum TaskStatus {
  pending,
  inProgress,
  completed;

  String get label {
    switch (this) {
      case TaskStatus.pending:
        return 'Pendiente';
      case TaskStatus.inProgress:
        return 'En Progreso';
      case TaskStatus.completed:
        return 'Completada';
    }
  }
}

/// Categorías predefinidas
enum Category {
  work,
  personal,
  shopping,
  health,
  study,
  other;

  String get label {
    switch (this) {
      case Category.work:
        return 'Trabajo';
      case Category.personal:
        return 'Personal';
      case Category.shopping:
        return 'Compras';
      case Category.health:
        return 'Salud';
      case Category.study:
        return 'Estudio';
      case Category.other:
        return 'Otro';
    }
  }

  String get icon {
    switch (this) {
      case Category.work:
        return '💼';
      case Category.personal:
        return '🏠';
      case Category.shopping:
        return '🛒';
      case Category.health:
        return '💚';
      case Category.study:
        return '📚';
      case Category.other:
        return '📌';
    }
  }
}

/// Entidad de tarea siguiendo principios de Clean Architecture
class Task extends Equatable {
  final String id;
  final String title;
  final String description;
  final DateTime? dueDate;
  final Priority priority;
  final TaskStatus status;
  final Category category;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  const Task({
    required this.id,
    required this.title,
    this.description = '',
    this.dueDate,
    required this.priority,
    required this.status,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
  });

  /// Constructor para crear una nueva tarea
  factory Task.create({
    required String id,
    required String title,
    String description = '',
    DateTime? dueDate,
    Priority priority = Priority.medium,
    Category category = Category.personal,
  }) {
    final now = DateTime.now();
    return Task(
      id: id,
      title: title,
      description: description,
      dueDate: dueDate,
      priority: priority,
      status: TaskStatus.pending,
      category: category,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Copia de la tarea con cambios opcionales
  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    bool clearDueDate = false,
    Priority? priority,
    TaskStatus? status,
    Category? category,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      priority: priority ?? this.priority,
      status: status ?? this.status,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  /// Verifica si la tarea está vencida
  bool get isOverdue {
    if (dueDate == null || status == TaskStatus.completed) return false;
    return dueDate!.isBefore(DateTime.now());
  }

  /// Verifica si la tarea vence hoy
  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    dueDate,
    priority,
    status,
    category,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}