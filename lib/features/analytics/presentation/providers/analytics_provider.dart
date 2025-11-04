import 'package:flutter/material.dart';

/// Provider simple para analytics
/// En una implementación real, podría conectarse a la capa de dominio
class AnalyticsProvider extends ChangeNotifier {
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<void> loadAnalytics() async {
    _isLoading = true;
    notifyListeners();

    // Simular carga de datos
    await Future.delayed(const Duration(milliseconds: 500));

    _isLoading = false;
    notifyListeners();
  }
}