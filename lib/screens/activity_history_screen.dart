import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/app_background.dart';

class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({super.key});

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  List<dynamic>? _activities;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchActivities();
  }

  Future<void> _fetchActivities() async {
    setState(() => _isLoading = true);
    final data = await ApiService.getActivities();
    setState(() {
      if (data != null) {
        _activities = data.reversed.toList();
      } else {
        _activities = [];
      }
      _isLoading = false;
    });
  }

  IconData _getIconForActivity(String type) {
    type = type.toLowerCase();
    if (type.contains('run')) return Icons.directions_run_rounded;
    if (type.contains('walk')) return Icons.directions_walk_rounded;
    if (type.contains('cycle') || type.contains('bike')) return Icons.directions_bike_rounded;
    if (type.contains('swim')) return Icons.pool_rounded;
    if (type.contains('gym') || type.contains('weight')) return Icons.fitness_center_rounded;
    if (type.contains('yoga')) return Icons.self_improvement_rounded;
    return Icons.local_fire_department_rounded;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Activity History'),
        surfaceTintColor: Colors.transparent,
      ),
      body: AppBackground(
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _fetchActivities,
            child: _activities == null || _activities!.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history_rounded, size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        Text(
                          'No activities yet',
                          style: TextStyle(color: Colors.grey[600], fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    itemCount: _activities!.length,
                    itemBuilder: (context, index) {
                      final activity = _activities![index];
                      final activityId = activity['id'] as int?;
                      final type = activity['activity_type'] ?? 'Unknown';
                      final duration = activity['duration_minutes'] ?? 0;
                      final calories = activity['calories_burned'] ?? 0;
                      final dateStr = activity['date'] ?? '';

                      final tile = Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              _getIconForActivity(type),
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          title: Text(
                            type,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '$dateStr • $duration min',
                              style: TextStyle(color: Colors.grey[600], fontSize: 13),
                            ),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${calories.toStringAsFixed(0)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              const Text(
                                'kcal',
                                style: TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                              IconButton(
                                onPressed: activityId == null
                                    ? null
                                    : () async {
                                        final deleted = await ApiService.deleteActivity(activityId);
                                        if (deleted) {
                                          setState(() => _activities!.removeAt(index));
                                        } else if (mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Failed to delete activity')),
                                          );
                                        }
                                      },
                                icon: Icon(Icons.delete_outline, size: 18, color: Colors.grey[400]),
                              ),
                            ],
                          ),
                        ),
                      );

                      if (activityId == null) {
                        return tile;
                      }

                      return Dismissible(
                        key: ValueKey(activityId),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(Icons.delete_rounded, color: Colors.red),
                        ),
                        onDismissed: (_) async {
                          final deleted = await ApiService.deleteActivity(activityId);
                          if (!deleted && mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Failed to delete activity')),
                            );
                          }
                          _fetchActivities();
                        },
                        child: tile,
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}
