import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/app_background.dart';

class AddActivityScreen extends StatefulWidget {
  const AddActivityScreen({super.key});

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  final _typeController = TextEditingController();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _stepsController = TextEditingController();
  final List<Map<String, dynamic>> _pendingActivities = [];
  bool _isLoading = false;

  Map<String, dynamic>? _buildActivityPayload() {
    final type = _typeController.text.trim();
    final duration = int.tryParse(_durationController.text.trim()) ?? 0;
    final calories = double.tryParse(_caloriesController.text.trim()) ?? 0;
    final steps = int.tryParse(_stepsController.text.trim()) ?? 0;

    if (type.isEmpty || duration <= 0) {
      return null;
    }

    return {
      "activity_type": type,
      "duration_minutes": duration,
      "calories_burned": calories,
      "steps": steps > 0 ? steps : null,
    };
  }

  void _clearInputs() {
    _typeController.clear();
    _durationController.clear();
    _caloriesController.clear();
    _stepsController.clear();
  }

  void _addToList() {
    final payload = _buildActivityPayload();
    if (payload == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid activity details')),
      );
      return;
    }

    setState(() {
      _pendingActivities.add(payload);
    });
    _clearInputs();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Activity added to list')),
    );
  }

  Future<void> _saveActivities() async {
    final payload = _buildActivityPayload();
    final batch = List<Map<String, dynamic>>.from(_pendingActivities);

    if (payload != null) {
      batch.add(payload);
    }

    if (batch.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid activity details')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final success = batch.length == 1
        ? await ApiService.addActivity(
            batch.first['activity_type'],
            batch.first['duration_minutes'],
            (batch.first['calories_burned'] as num).toDouble(),
            (batch.first['steps'] ?? 0) as int,
          )
        : await ApiService.addActivitiesBatch(batch);
    setState(() => _isLoading = false);

    if (success) {
      if (mounted) Navigator.pop(context);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save activities')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Activity'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: AppBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "What did you do?",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                "Track your workout and keep your progress going",
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 32),
              _buildInputField(
                controller: _typeController,
                label: 'Activity Type',
                hint: 'e.g. Running, Yoga, Gym',
                icon: Icons.fitness_center_rounded,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildInputField(
                      controller: _durationController,
                      label: 'Duration',
                      hint: 'Minutes',
                      icon: Icons.timer_rounded,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildInputField(
                      controller: _caloriesController,
                      label: 'Calories',
                      hint: 'kcal',
                      icon: Icons.local_fire_department_rounded,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildInputField(
                controller: _stepsController,
                label: 'Steps',
                hint: 'Optional',
                icon: Icons.directions_walk_rounded,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : _addToList,
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Add to list'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveActivities,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(
                              _pendingActivities.isNotEmpty ? 'Save All' : 'Save Workout',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
              if (_pendingActivities.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  'Pending Activities',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ..._pendingActivities.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['activity_type'] ?? 'Activity',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item['duration_minutes']} min • ${item['calories_burned']} kcal',
                                style: TextStyle(color: Colors.grey[600], fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() => _pendingActivities.removeAt(index)),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 22),
          ),
        ),
      ],
    );
  }
}
