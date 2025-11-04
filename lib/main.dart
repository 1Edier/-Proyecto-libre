import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/config/router/app_router.dart';
import 'core/config/theme/app_theme.dart';
import 'features/tasks/data/datasources/task_local_datasource.dart';
import 'features/tasks/data/repositories/task_repository_impl.dart';
import 'features/tasks/domain/usecases/create_task.dart';
import 'features/tasks/domain/usecases/delete_task.dart';
import 'features/tasks/domain/usecases/get_tasks.dart';
import 'features/tasks/domain/usecases/update_task.dart';
import 'features/tasks/presentation/providers/task_provider.dart';
import 'features/analytics/presentation/providers/analytics_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar base de datos
  final datasource = TaskLocalDatasource();
  await datasource.database; // Asegura que la BD esté lista

  // Configurar repositorio
  final repository = TaskRepositoryImpl(datasource);

  // Configurar use cases
  final getTasks = GetTasks(repository);
  final createTask = CreateTask(repository);
  final updateTask = UpdateTask(repository);
  final deleteTask = DeleteTask(repository);

  runApp(
    MultiProvider(
      providers: [
        // Provider de tareas con inyección de dependencias
        ChangeNotifierProvider(
          create: (_) => TaskProvider(
            getTasks: getTasks,
            createTask: createTask,
            updateTask: updateTask,
            deleteTask: deleteTask,
          ),
        ),
        // Provider de analytics
        ChangeNotifierProvider(
          create: (_) => AnalyticsProvider(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'TaskFlow AI',
      debugShowCheckedModeBanner: false,

      // Configuración de temas
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.system,

      // Configuración de idioma
      locale: const Locale('es', 'MX'),
      supportedLocales: const [
        Locale('es', 'MX'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Configuración de rutas
      routerConfig: AppRouter.router,
    );
  }
}