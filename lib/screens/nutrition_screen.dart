import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../widgets/app_background.dart';

class NutritionScreen extends StatelessWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Nutrition')),
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Macro Breakdown',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    SizedBox(height: 200, child: PieChart(_buildPieData())),
                    const SizedBox(height: 16),
                    _LegendItem(
                      color: const Color(0xFF00C2FF),
                      label: 'Carbs',
                      value: '45%',
                    ),
                    _LegendItem(
                      color: const Color(0xFFB6FF3B),
                      label: 'Protein',
                      value: '30%',
                    ),
                    _LegendItem(
                      color: const Color(0xFFFF6B3D),
                      label: 'Fats',
                      value: '25%',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _NutritionCard(
                title: 'Hydration',
                value: '1.8L',
                subtitle: 'Goal 2.5L',
                color: const Color(0xFF00C2FF),
              ),
              const SizedBox(height: 16),
              _NutritionCard(
                title: 'Meal Quality',
                value: 'Good',
                subtitle: '2 meals logged',
                color: const Color(0xFFB6FF3B),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PieChartData _buildPieData() {
    return PieChartData(
      sectionsSpace: 2,
      centerSpaceRadius: 46,
      sections: [
        PieChartSectionData(
          color: const Color(0xFF00C2FF),
          value: 45,
          title: '45%',
          radius: 60,
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        PieChartSectionData(
          color: const Color(0xFFB6FF3B),
          value: 30,
          title: '30%',
          radius: 60,
          titleStyle: const TextStyle(
            color: Color(0xFF0B1F2A),
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        PieChartSectionData(
          color: const Color(0xFFFF6B3D),
          value: 25,
          title: '25%',
          radius: 60,
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final String value;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Text(value, style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }
}

class _NutritionCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  const _NutritionCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.restaurant_rounded, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(subtitle, style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
    );
  }
}
