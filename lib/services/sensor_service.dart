import 'package:sensors_plus/sensors_plus.dart';

class SensorService {
  // Obtener el stream del acelerómetro (filtrado de gravedad)
  Stream<UserAccelerometerEvent> get userAccelerometerEvents {
    return userAccelerometerEventStream();
  }

  // Obtener el stream del giroscopio
  Stream<GyroscopeEvent> get gyroscopeEvents {
    return gyroscopeEventStream();
  }
}
