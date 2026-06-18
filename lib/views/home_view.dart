import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../viewmodels/step_counter_viewmodel.dart';
import 'history_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'PasoInteligente',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.5),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: AppTheme.primary),
            tooltip: 'Ver Historial',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryView()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppTheme.textSecondary),
            tooltip: 'Configurar Meta',
            onPressed: () => _showGoalDialog(context),
          ),
        ],
      ),
      body: Consumer<StepCounterViewModel>(
        builder: (context, vm, child) {
          if (vm.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            );
          }

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                // Círculo del Progreso de Pasos
                _buildProgressRing(context, vm),
                const SizedBox(height: 35),
                
                // Tarjetas de Métricas principales (Calorías y Distancia)
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Calorías',
                        value: '${vm.calories.toStringAsFixed(1)} kcal',
                        icon: Icons.local_fire_department_rounded,
                        color: AppTheme.calories,
                        gradient: AppTheme.caloriesGradient,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Distancia',
                        value: '${vm.distance.toStringAsFixed(2)} km',
                        icon: Icons.directions_run_rounded,
                        color: AppTheme.distance,
                        gradient: AppTheme.distanceGradient,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),

                // Tarjeta de Sensores en Tiempo Real
                _buildSensorVisualizer(context, vm),
                const SizedBox(height: 25),

                // Panel de Control (Modo Simulación, Reinicio)
                _buildControlPanel(context, vm),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  // Widget para el anillo de progreso circular
  Widget _buildProgressRing(BuildContext context, StepCounterViewModel vm) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Sombra de brillo detrás del círculo
          Container(
            width: 210,
            height: 210,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withValues(alpha: 0.08),
                  blurRadius: 35,
                  spreadRadius: 5,
                ),
              ],
            ),
          ),
          // Indicador circular de fondo
          const SizedBox(
            width: 220,
            height: 220,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: 14,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1E293B)),
            ),
          ),
          // Indicador circular de progreso activo
          SizedBox(
            width: 220,
            height: 220,
            child: CircularProgressIndicator(
              value: vm.progressPercentage,
              strokeWidth: 14,
              strokeCap: StrokeCap.round,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
            ),
          ),
          // Texto interno
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.directions_walk_rounded,
                size: 38,
                color: vm.isSimulating ? AppTheme.secondary : AppTheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                vm.steps.toString(),
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Meta: ${vm.dailyGoal}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary,
                    ),
              ),
              const SizedBox(height: 6),
              // Píldora que indica estado
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: vm.isSimulating 
                      ? AppTheme.secondary.withValues(alpha: 0.15)
                      : (vm.isSensorsActive ? AppTheme.primary.withValues(alpha: 0.15) : AppTheme.textMuted.withValues(alpha: 0.15)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  vm.isSimulating 
                      ? 'SIMULANDO' 
                      : (vm.isSensorsActive ? 'SENSORES ACTIVOS' : 'SENSORES INACTIVOS'),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: vm.isSimulating 
                        ? AppTheme.secondary 
                        : (vm.isSensorsActive ? AppTheme.primary : AppTheme.textSecondary),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Tarjeta de Métrica (Distancia / Calorías)
  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Gradient gradient,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget visualizador de sensores en tiempo real
  Widget _buildSensorVisualizer(BuildContext context, StepCounterViewModel vm) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Sensores en Tiempo Real',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Icon(
                  Icons.sensors_rounded,
                  color: vm.isSensorsActive ? AppTheme.secondary : AppTheme.textMuted,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 15),
            
            // Sección Acelerómetro
            const Text(
              'Acelerómetro (Fuerza G sin Gravedad)',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildSensorBar('Magnitud', vm.accelMagnitude, max: 10.0, color: AppTheme.primary),
            Row(
              children: [
                Expanded(child: _buildSensorAxis('X', vm.accelX)),
                Expanded(child: _buildSensorAxis('Y', vm.accelY)),
                Expanded(child: _buildSensorAxis('Z', vm.accelZ)),
              ],
            ),

            const SizedBox(height: 18),
            const Divider(),
            const SizedBox(height: 10),

            // Sección Giroscopio
            const Text(
              'Giroscopio (Rotación rad/s)',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildSensorBar('Magnitud Rot.', vm.gyroMagnitude, max: 5.0, color: AppTheme.calories),
            Row(
              children: [
                Expanded(child: _buildSensorAxis('X', vm.gyroX)),
                Expanded(child: _buildSensorAxis('Y', vm.gyroY)),
                Expanded(child: _buildSensorAxis('Z', vm.gyroZ)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorAxis(String axis, double value) {
    return Column(
      children: [
        Text(axis, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
        Text(
          value.toStringAsFixed(2),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
        ),
      ],
    );
  }

  Widget _buildSensorBar(String label, double value, {required double max, required Color color}) {
    final double fraction = (value / max).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
              Text(
                value.toStringAsFixed(2),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: fraction,
              backgroundColor: Colors.white.withValues(alpha: 0.05),
              color: color,
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  // Panel de control (Simulación y reinicio)
  Widget _buildControlPanel(BuildContext context, StepCounterViewModel vm) {
    return Card(
      color: AppTheme.surface.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      vm.isSimulating ? Icons.directions_run_rounded : Icons.directions_walk_rounded,
                      color: vm.isSimulating ? AppTheme.secondary : AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Simular Pasos',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          vm.isSimulating ? 'Generando pasos virtuales...' : 'Usar en emuladores o PC',
                          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
                Switch.adaptive(
                  value: vm.isSimulating,
                  activeThumbColor: AppTheme.secondary,
                  onChanged: (value) => vm.toggleSimulation(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () => _confirmResetDialog(context, vm),
                  icon: const Icon(Icons.refresh_rounded, color: Colors.redAccent, size: 18),
                  label: const Text(
                    'Reiniciar Hoy',
                    style: TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _confirmClearAllDialog(context, vm),
                  icon: const Icon(Icons.delete_sweep_rounded, color: AppTheme.textSecondary, size: 18),
                  label: const Text(
                    'Borrar Historial',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Diálogo para cambiar la meta diaria
  void _showGoalDialog(BuildContext context) {
    final vm = Provider.of<StepCounterViewModel>(context, listen: false);
    final controller = TextEditingController(text: vm.dailyGoal.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Meta Diaria de Pasos'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Número de pasos',
              hintText: 'Ej. 10000',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                final int? goal = int.tryParse(controller.text);
                if (goal != null && goal > 0) {
                  vm.updateDailyGoal(goal);
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.black,
              ),
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  // Confirmación de reinicio de hoy
  void _confirmResetDialog(BuildContext context, StepCounterViewModel vm) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('¿Reiniciar Hoy?'),
          content: const Text('Esta acción pondrá a cero tus pasos, calorías y distancia de hoy. No afecta al historial de días anteriores.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                vm.resetToday();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
              child: const Text('Reiniciar'),
            ),
          ],
        );
      },
    );
  }

  // Confirmación de borrado completo
  void _confirmClearAllDialog(BuildContext context, StepCounterViewModel vm) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('¿Borrar Todo el Historial?'),
          content: const Text('Se eliminarán todos los registros guardados permanentemente, incluyendo los datos de hoy. ¿Estás seguro?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                vm.clearAllHistory();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
              child: const Text('Borrar Todo'),
            ),
          ],
        );
      },
    );
  }
}
