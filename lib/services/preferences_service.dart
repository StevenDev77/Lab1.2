import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/step_history_model.dart';

class PreferencesService {
  static const String _historyKey = 'step_history';
  static const String _goalKey = 'daily_step_goal';

  // Obtener el historial completo
  Future<List<StepHistoryModel>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonStr = prefs.getString(_historyKey);
    if (jsonStr == null) return [];

    try {
      final List<dynamic> decodedList = jsonDecode(jsonStr);
      return decodedList
          .map((item) => StepHistoryModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // Si hay un error decodificando, retornamos una lista vacía
      return [];
    }
  }

  // Guardar o actualizar el registro de un día específico
  Future<void> saveDayRecord(StepHistoryModel record) async {
    final prefs = await SharedPreferences.getInstance();
    final List<StepHistoryModel> currentHistory = await getHistory();

    // Buscar si ya existe registro para esta fecha
    final int existingIndex = currentHistory.indexWhere((item) => item.date == record.date);

    if (existingIndex >= 0) {
      // Si existe, lo actualizamos
      currentHistory[existingIndex] = record;
    } else {
      // Si no existe, lo agregamos al inicio de la lista
      currentHistory.insert(0, record);
    }

    // Guardar la lista actualizada
    final List<Map<String, dynamic>> jsonList =
        currentHistory.map((item) => item.toJson()).toList();
    await prefs.setString(_historyKey, jsonEncode(jsonList));
  }

  // Obtener la meta diaria de pasos (por defecto 10,000)
  Future<int> getDailyGoal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_goalKey) ?? 10000;
  }

  // Guardar meta de pasos
  Future<void> saveDailyGoal(int goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_goalKey, goal);
  }

  // Limpiar el historial (opcional, para depuración/pruebas)
  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }
}
