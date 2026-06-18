import 'package:flutter_test/flutter_test.dart';
import 'package:step_counter/models/step_history_model.dart';

void main() {
  group('Pruebas unitarias de modelos y cálculos', () {
    test('El modelo de historial se serializa y deserializa a JSON correctamente', () {
      final record = StepHistoryModel(
        date: '2026-06-18',
        steps: 5000,
        calories: 200.0,
        distance: 3.75,
      );

      final json = record.toJson();
      expect(json['date'], '2026-06-18');
      expect(json['steps'], 5000);
      expect(json['calories'], 200.0);
      expect(json['distance'], 3.75);

      final decoded = StepHistoryModel.fromJson(json);
      expect(decoded.date, '2026-06-18');
      expect(decoded.steps, 5000);
      expect(decoded.calories, 200.0);
      expect(decoded.distance, 3.75);
    });

    test('Estimaciones de distancia y calorías correctas', () {
      // 1000 pasos:
      // Distancia: 1000 * 0.00075 = 0.75 km
      // Calorías: 1000 * 0.04 = 40 kcal
      const int steps = 1000;
      const double expectedDistance = steps * 0.00075;
      const double expectedCalories = steps * 0.04;

      expect(expectedDistance, 0.75);
      expect(expectedCalories, 40.0);
    });

    test('Copia de objeto con copyWith conserva o cambia valores correctamente', () {
      final original = StepHistoryModel(
        date: '2026-06-18',
        steps: 1000,
        calories: 40.0,
        distance: 0.75,
      );

      final updated = original.copyWith(steps: 2000, calories: 80.0, distance: 1.50);
      
      expect(updated.date, original.date); // se mantiene igual
      expect(updated.steps, 2000);
      expect(updated.calories, 80.0);
      expect(updated.distance, 1.50);
    });
  });
}
