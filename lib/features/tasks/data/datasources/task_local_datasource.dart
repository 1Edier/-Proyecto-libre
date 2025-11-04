import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task_model.dart';
import '../../domain/entities/task.dart';

/// Datasource local usando SQLite para persistencia de tareas
class TaskLocalDatasource {
  static Database? _database;
  static const String tableName = 'tasks';

  /// Obtiene la instancia de la base de datos
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Inicializa la base de datos
  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'taskflow.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  /// Crea la tabla de tareas
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        dueDate TEXT,
        priority INTEGER NOT NULL,
        status INTEGER NOT NULL,
        category INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        isDeleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Índices para mejorar el rendimiento
    await db.execute('CREATE INDEX idx_status ON $tableName(status)');
    await db.execute('CREATE INDEX idx_category ON $tableName(category)');
    await db.execute('CREATE INDEX idx_dueDate ON $tableName(dueDate)');
  }

  /// Inserta una nueva tarea
  Future<TaskModel> insertTask(TaskModel task) async {
    final db = await database;
    await db.insert(
      tableName,
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return task;
  }

  /// Obtiene todas las tareas no eliminadas
  Future<List<TaskModel>> getTasks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'isDeleted = ?',
      whereArgs: [0],
      orderBy: 'createdAt DESC',
    );

    return List.generate(maps.length, (i) => TaskModel.fromMap(maps[i]));
  }

  /// Obtiene una tarea por ID
  Future<TaskModel?> getTaskById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ? AND isDeleted = ?',
      whereArgs: [id, 0],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return TaskModel.fromMap(maps.first);
  }

  /// Actualiza una tarea
  Future<TaskModel> updateTask(TaskModel task) async {
    final db = await database;
    await db.update(
      tableName,
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
    return task;
  }

  /// Elimina una tarea (soft delete)
  Future<void> deleteTask(String id) async {
    final db = await database;
    await db.update(
      tableName,
      {'isDeleted': 1, 'updatedAt': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Obtiene tareas por estado
  Future<List<TaskModel>> getTasksByStatus(TaskStatus status) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'status = ? AND isDeleted = ?',
      whereArgs: [status.index, 0],
      orderBy: 'createdAt DESC',
    );

    return List.generate(maps.length, (i) => TaskModel.fromMap(maps[i]));
  }

  /// Obtiene tareas por categoría
  Future<List<TaskModel>> getTasksByCategory(Category category) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'category = ? AND isDeleted = ?',
      whereArgs: [category.index, 0],
      orderBy: 'createdAt DESC',
    );

    return List.generate(maps.length, (i) => TaskModel.fromMap(maps[i]));
  }

  /// Obtiene estadísticas generales
  Future<Map<String, dynamic>> getStatistics() async {
    final db = await database;

    // Total de tareas
    final totalResult = await db.rawQuery(
        'SELECT COUNT(*) as total FROM $tableName WHERE isDeleted = 0'
    );
    final total = Sqflite.firstIntValue(totalResult) ?? 0;

    // Tareas completadas
    final completedResult = await db.rawQuery(
        'SELECT COUNT(*) as completed FROM $tableName WHERE status = ? AND isDeleted = 0',
        [TaskStatus.completed.index]
    );
    final completed = Sqflite.firstIntValue(completedResult) ?? 0;

    // Tareas pendientes
    final pendingResult = await db.rawQuery(
        'SELECT COUNT(*) as pending FROM $tableName WHERE status = ? AND isDeleted = 0',
        [TaskStatus.pending.index]
    );
    final pending = Sqflite.firstIntValue(pendingResult) ?? 0;

    // Tareas en progreso
    final inProgressResult = await db.rawQuery(
        'SELECT COUNT(*) as inProgress FROM $tableName WHERE status = ? AND isDeleted = 0',
        [TaskStatus.inProgress.index]
    );
    final inProgress = Sqflite.firstIntValue(inProgressResult) ?? 0;

    // Tareas por categoría
    final categoryResult = await db.rawQuery('''
      SELECT category, COUNT(*) as count 
      FROM $tableName 
      WHERE isDeleted = 0 
      GROUP BY category
    ''');

    final categoryCounts = <String, int>{};
    for (var row in categoryResult) {
      final category = Category.values[row['category'] as int];
      categoryCounts[category.label] = row['count'] as int;
    }

    // Tareas por prioridad
    final priorityResult = await db.rawQuery('''
      SELECT priority, COUNT(*) as count 
      FROM $tableName 
      WHERE isDeleted = 0 
      GROUP BY priority
    ''');

    final priorityCounts = <String, int>{};
    for (var row in priorityResult) {
      final priority = Priority.values[row['priority'] as int];
      priorityCounts[priority.label] = row['count'] as int;
    }

    return {
      'total': total,
      'completed': completed,
      'pending': pending,
      'inProgress': inProgress,
      'completionRate': total > 0 ? (completed / total * 100) : 0.0,
      'byCategory': categoryCounts,
      'byPriority': priorityCounts,
    };
  }

  /// Cierra la conexión a la base de datos
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}