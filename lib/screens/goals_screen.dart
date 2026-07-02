import 'package:flutter/material.dart';
import '../widgets/app_background.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final goals = const [
      _GoalItem('Daily Steps', '8,500', 0.72, Icons.directions_walk_rounded, Color(0xFF00C2FF)),
      _GoalItem('Workout Minutes', '45', 0.58, Icons.timer_rounded, Color(0xFFFF6B3D)),
      _GoalItem('Calories Burned', '520', 0.43, Icons.local_fire_department_rounded, Color(0xFFB6FF3B)),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Goals'),
      ),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
          Text('Today\'s Targets', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          ...goals.map((goal) => _GoalCard(item: goal)).toList(),
          const SizedBox(height: 16),
          _GoalBanner(
            title: 'Build a 4-week plan',
            subtitle: 'Personalize your goal to match your energy level.',
            actionText: 'Customize',
            onTap: () {},
          ),
          ],
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final _GoalItem item;

  const _GoalCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(item.icon, color: item.color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 6),
                    Text(item.value, style: TextStyle(color: Colors.grey[600])),
                  ],
                ),
              ),
              Text('${(item.progress * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: item.progress,
              minHeight: 10,
              backgroundColor: item.color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation(item.color),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final String actionText;
  final VoidCallback onTap;

  const _GoalBanner({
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
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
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

class _GoalItem {
  final String title;
  final String value;
  final double progress;
  final IconData icon;
  final Color color;

  const _GoalItem(this.title, this.value, this.progress, this.icon, this.color);
}
