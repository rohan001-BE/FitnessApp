import 'package:flutter/material.dart';
import '../widgets/app_background.dart';

class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final workouts = [
      _WorkoutPlan('Power Strength', '45 min', 'Strength', const Color(0xFF00C2FF)),
      _WorkoutPlan('HIIT Ignite', '28 min', 'Cardio', const Color(0xFFB6FF3B)),
      _WorkoutPlan('Core Sculpt', '32 min', 'Core', const Color(0xFFFF6B3D)),
      _WorkoutPlan('Mobility Flow', '20 min', 'Recovery', const Color(0xFF7C8CFF)),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Workouts'),
      ),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
          Text(
            'Today\'s Picks',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          ...workouts.asMap().entries.map((entry) {
            final index = entry.key;
            final workout = entry.value;
            return TweenAnimationBuilder<double>(
              duration: Duration(milliseconds: 300 + (index * 120)),
              tween: Tween(begin: 0.0, end: 1.0),
              curve: Curves.easeOut,
              builder: (context, value, child) => Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - value)),
                  child: child,
                ),
              ),
              child: _WorkoutCard(plan: workout),
            );
          }).toList(),
          const SizedBox(height: 16),
          _QuickBanner(
            title: 'Build Your Plan',
            subtitle: 'Mix cardio, strength, and recovery sessions',
            actionText: 'Create',
            onTap: () => Navigator.pushNamed(context, '/goals'),
          ),
          ],
        ),
      ),
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  final _WorkoutPlan plan;

  const _WorkoutCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: plan.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.fitness_center_rounded, color: plan.color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plan.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 6),
                Text('${plan.duration} • ${plan.type}', style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/add_activity'),
            style: ElevatedButton.styleFrom(
              backgroundColor: plan.color,
              foregroundColor: const Color(0xFF0B1F2A),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }
}

class _QuickBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final String actionText;
  final VoidCallback onTap;

  const _QuickBanner({
    required this.title,
    required this.subtitle,
    required this.actionText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0B1F2A), Color(0xFF123B4B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 6),
                Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.75))),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB6FF3B),
              foregroundColor: const Color(0xFF0B1F2A),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(actionText),
          ),
        ],
      ),
    );
  }
}

class _WorkoutPlan {
  final String name;
  final String duration;
  final String type;
  final Color color;

  _WorkoutPlan(this.name, this.duration, this.type, this.color);
}
