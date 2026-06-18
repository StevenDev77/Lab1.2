import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/step_history_model.dart';
import '../services/preferences_service.dart';
import '../services/sensor_service.dart';

class StepCounterViewModel extends ChangeNotifier {
  final PreferencesService _prefsService = PreferencesService();
  final SensorService _sensorService = SensorService();

  // Streams Subscriptions
  StreamSubscription? _accelerometerSubscription;
  StreamSubscription? _gyroscopeSubscription;

  // State Variables
  int _steps = 0;
  double _calories = 0.0;
  double _distance = 0.0;
  int _dailyGoal = 10000;
  bool _isSensorsActive = false;
  List<StepHistoryModel> _history = [];
  bool _isLoading = true;

  // Real-time sensor values (for debug / visual cards)
  double _accelX = 0.0;
  double _accelY = 0.0;
  double _accelZ = 0.0;
  double _gyroX = 0.0;
  double _gyroY = 0.0;
  double _gyroZ = 0.0;
  double _accelMagnitude = 0.0;
  double _gyroMagnitude = 0.0;

  // Simulation variables
  bool _isSimulating = false;
  Timer? _simulationTimer;

  // Step detection algorithm helpers
  double _smoothedAccel = 0.0;
  final double _filterFactor = 0.2; // Filtro de paso bajo
  final double _stepThreshold = 2.2; // Umbral de aceleración lineal del usuario en m/s^2 (sin gravedad)
  final double _resetThreshold = 0.8;
  final double _gyroActiveThreshold = 0.3; // Giroscopio debe registrar rotación para confirmar paso (en rad/s)
  bool _wasAboveThreshold = false;
  DateTime _lastStepTime = DateTime.now();
  static const int _refractoryPeriodMs = 350; // Período de refracción para evitar doble conteo

  // Getters
  int get steps => _steps;
  double get calories => _calories;
  double get distance => _distance;
  int get dailyGoal => _dailyGoal;
  bool get isSensorsActive => _isSensorsActive;
  List<StepHistoryModel> get history => _history;
  bool get isLoading => _isLoading;
  bool get isSimulating => _isSimulating;

  double get accelX => _accelX;
  double get accelY => _accelY;
  double get accelZ => _accelZ;
  double get gyroX => _gyroX;
  double get gyroY => _gyroY;
  double get gyroZ => _gyroZ;
  double get accelMagnitude => _accelMagnitude;
  double get gyroMagnitude => _gyroMagnitude;

  double get progressPercentage => (_steps / _dailyGoal).clamp(0.0, 1.0);

  // Constructor
  StepCounterViewModel() {
    _init();
  }

  // Inicialización de la base de datos y restauración del día de hoy
  Future<void> _init() async {
    _isLoading = true;
    notifyListeners();

    _dailyGoal = await _prefsService.getDailyGoal();
    await loadHistory();
    await _loadTodayData();

    _isLoading = false;
    notifyListeners();

    // Activar los sensores por defecto al iniciar
    startSensors();
  }

  // Cargar el historial desde shared_preferences
  Future<void> loadHistory() async {
    _history = await _prefsService.getHistory();
    notifyListeners();
  }

  // Cargar la información de hoy (si ya existe un registro guardado)
  Future<void> _loadTodayData() async {
    final todayStr = _getTodayDateString();
    final todayRecord = _history.firstWhere(
      (item) => item.date == todayStr,
      orElse: () => StepHistoryModel(date: todayStr, steps: 0, calories: 0.0, distance: 0.0),
    );

    _steps = todayRecord.steps;
    _calories = todayRecord.calories;
    _distance = todayRecord.distance;
  }

  // Obtener fecha de hoy formateada
  String _getTodayDateString() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  // Iniciar la escucha de sensores
  void startSensors() {
    if (_isSensorsActive) return;

    _isSensorsActive = true;

    // Escuchar el Giroscopio para actualizar lecturas y detectar rotación
    _gyroscopeSubscription = _sensorService.gyroscopeEvents.listen(
      (event) {
        _gyroX = event.x;
        _gyroY = event.y;
        _gyroZ = event.z;
        _gyroMagnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
        notifyListeners();
      },
      onError: (error) {
        debugPrint("Error de giroscopio: $error");
      },
    );

    // Escuchar el Acelerómetro de Usuario (con gravedad ya removida)
    _accelerometerSubscription = _sensorService.userAccelerometerEvents.listen(
      (event) {
        _accelX = event.x;
        _accelY = event.y;
        _accelZ = event.z;
        
        // Calcular magnitud de la aceleración lineal
        _accelMagnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);

        // Aplicar filtro de paso bajo para suavizar ruido
        _smoothedAccel = (_smoothedAccel * (1 - _filterFactor)) + (_accelMagnitude * _filterFactor);

        // Algoritmo de detección inteligente de pasos
        _processStepDetection();
        
        notifyListeners();
      },
      onError: (error) {
        debugPrint("Error de acelerómetro: $error");
      },
    );

    notifyListeners();
  }

  // Detener la escucha de sensores
  void stopSensors() {
    _accelerometerSubscription?.cancel();
    _gyroscopeSubscription?.cancel();
    _isSensorsActive = false;
    notifyListeners();
  }

  // Procesar detección de paso basado en acelerómetro + giroscopio
  void _processStepDetection() {
    final now = DateTime.now();

    // Requisito 1: La magnitud de aceleración supera el umbral de paso.
    // Requisito 2: El giroscopio detecta un movimiento mínimo de rotación (evita vibraciones lineales simples).
    // Requisito 3: Ha pasado el tiempo mínimo de refracción desde el último paso (evita doble conteo).
    if (_smoothedAccel > _stepThreshold && !_wasAboveThreshold) {
      final msSinceLastStep = now.difference(_lastStepTime).inMilliseconds;
      
      if (msSinceLastStep > _refractoryPeriodMs && _gyroMagnitude > _gyroActiveThreshold) {
        _registerStep();
        _lastStepTime = now;
        _wasAboveThreshold = true;
      }
    } 
    // Resetear el estado cuando la aceleración baja lo suficiente
    else if (_smoothedAccel < _resetThreshold && _wasAboveThreshold) {
      _wasAboveThreshold = false;
    }
  }

  // Registrar un paso e incrementar métricas
  void _registerStep() {
    _steps++;
    _distance = _steps * 0.00075; // Estimación: 0.75 metros por paso (en kilómetros)
    _calories = _steps * 0.04;   // Estimación: 0.04 kcal por paso

    _saveTodayDataLocally();
  }

  // Guardar datos en persistencia local
  Future<void> _saveTodayDataLocally() async {
    final todayRecord = StepHistoryModel(
      date: _getTodayDateString(),
      steps: _steps,
      calories: _calories,
      distance: _distance,
    );

    await _prefsService.saveDayRecord(todayRecord);
    // Recargar el historial para que se refleje inmediatamente si la vista de historial está abierta
    await loadHistory();
  }

  // Actualizar meta diaria
  Future<void> updateDailyGoal(int newGoal) async {
    _dailyGoal = newGoal;
    await _prefsService.saveDailyGoal(newGoal);
    notifyListeners();
  }

  // Activar o desactivar modo simulación
  void toggleSimulation() {
    _isSimulating = !_isSimulating;

    if (_isSimulating) {
      // Si simulamos pasos, pausamos los sensores físicos para que no dupliquen
      stopSensors();
      
      // Iniciar temporizador que registra pasos simulando caminata normal
      _simulationTimer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
        // Generar pequeñas oscilaciones visuales para los sensores
        final random = Random();
        _accelX = (random.nextDouble() - 0.5) * 4;
        _accelY = 1.5 + (random.nextDouble() * 3);
        _accelZ = (random.nextDouble() - 0.5) * 4;
        _accelMagnitude = sqrt(_accelX * _accelX + _accelY * _accelY + _accelZ * _accelZ);
        
        _gyroX = (random.nextDouble() - 0.5) * 2;
        _gyroY = (random.nextDouble() - 0.5) * 2;
        _gyroZ = (random.nextDouble() - 0.5) * 2;
        _gyroMagnitude = sqrt(_gyroX * _gyroX + _gyroY * _gyroY + _gyroZ * _gyroZ);

        _registerStep();
        notifyListeners();
      });
    } else {
      _simulationTimer?.cancel();
      // Volver a activar sensores físicos
      startSensors();
    }
    notifyListeners();
  }

  // Reiniciar datos del día actual
  Future<void> resetToday() async {
    _steps = 0;
    _calories = 0.0;
    _distance = 0.0;
    await _saveTodayDataLocally();
    notifyListeners();
  }

  // Limpiar historial completo
  Future<void> clearAllHistory() async {
    await _prefsService.clearHistory();
    _steps = 0;
    _calories = 0.0;
    _distance = 0.0;
    _history.clear();
    await _saveTodayDataLocally();
    notifyListeners();
  }

  @override
  void dispose() {
    stopSensors();
    _simulationTimer?.cancel();
    super.dispose();
  }
}
