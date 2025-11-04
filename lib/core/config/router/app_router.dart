import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/main_layout.dart';
import '../../../features/tasks/presentation/screens/tasks_screen.dart';
import '../../../features/tasks/presentation/screens/task_detail_screen.dart';
import '../../../features/tasks/presentation/screens/create_task_screen.dart';
import '../../../features/analytics/presentation/screens/analytics_screen.dart';
import '../../../features/profile/presentation/screens/profile_screen.dart';

/// Configuración de rutas con go_router
class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/tasks',
    routes: [
      // ShellRoute para mantener el layout con NavigationBar
      ShellRoute(
        builder: (context, state, child) {
          return MainLayout(child: child);
        },
        routes: [
          // Ruta: Tareas
          GoRoute(
            path: '/tasks',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const TasksScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
          ),

          // Ruta: Analytics
          GoRoute(
            path: '/analytics',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const AnalyticsScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
          ),

          // Ruta: Perfil
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const ProfileScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
          ),
        ],
      ),

      // Rutas independientes (sin NavigationBar)
      GoRoute(
        path: '/tasks/create',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const CreateTaskScreen(),
        ),
      ),

      GoRoute(
        path: '/tasks/:id',
        pageBuilder: (context, state) {
          final taskId = state.pathParameters['id']!;
          return MaterialPage(
            key: state.pageKey,
            child: TaskDetailScreen(taskId: taskId),
          );
        },
      ),
    ],
  );
}