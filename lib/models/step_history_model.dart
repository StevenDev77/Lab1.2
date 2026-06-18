class StepHistoryModel {
  final String date; // Formato: YYYY-MM-DD
  final int steps;
  final double calories; // kcal
  final double distance; // km

  StepHistoryModel({
    required this.date,
    required this.steps,
    required this.calories,
    required this.distance,
  });

  // Convertir a Map para JSON
  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'steps': steps,
      'calories': calories,
      'distance': distance,
    };
  }

  // Crear desde Map (JSON)
  factory StepHistoryModel.fromJson(Map<String, dynamic> json) {
    return StepHistoryModel(
      date: json['date'] as String,
      steps: json['steps'] as int,
      calories: (json['calories'] as num).toDouble(),
      distance: (json['distance'] as num).toDouble(),
    );
  }

  // Copiar objeto con modificaciones
  StepHistoryModel copyWith({
    String? date,
    int? steps,
    double? calories,
    double? distance,
  }) {
    return StepHistoryModel(
      date: date ?? this.date,
      steps: steps ?? this.steps,
      calories: calories ?? this.calories,
      distance: distance ?? this.distance,
    );
  }
}
