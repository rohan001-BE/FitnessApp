import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';
import '../widgets/app_background.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = true;
  String _userName = 'User';

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
    _fetchDashboardData();
  }

  Future<void> _loadUserInfo() async {
    final name = await ApiService.getUserName();
    if (name != null) {
      setState(() => _userName = name);
    }
  }

  Future<void> _fetchDashboardData() async {
    setState(() => _isLoading = true);
    final data = await ApiService.getDashboardSummary();
    setState(() {
      _dashboardData = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_dashboardData == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Failed to load dashboard data'),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _fetchDashboardData, child: const Text('Retry')),
          ],
        ),
      );
    }

    final todaySummary = _dashboardData!['today_summary'] ?? {'steps': 0, 'calories': 0, 'duration': 0};
    final weeklyStats = List<Map<String, dynamic>>.from(_dashboardData!['weekly_stats'] ?? []);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: RefreshIndicator(
          onRefresh: _fetchDashboardData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, $_userName!',
                          style: TextStyle(color: Colors.grey[600], fontSize: 16),
                        ),
                        Text(
                          'Ready for a workout?',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                        ),
                      ],
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: Badge(
                          child: Icon(Icons.notifications_none_rounded, color: Theme.of(context).colorScheme.primary),
                        ),
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Text(
                  "Today's Progress",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildAnimatedMetricCard(
                        index: 0,
                        title: 'Steps',
                        value: '${todaySummary['steps']}',
                        unit: 'steps',
                        icon: Icons.directions_walk_rounded,
                        color: const Color(0xFF00C2FF),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildAnimatedMetricCard(
                        index: 1,
                        title: 'Calories',
                        value: '${(todaySummary['calories'] as num).toStringAsFixed(0)}',
                        unit: 'kcal',
                        icon: Icons.local_fire_department_rounded,
                        color: const Color(0xFFFF6B3D),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildAnimatedMetricCard(
                  index: 2,
                  title: 'Active Duration',
                  value: '${todaySummary['duration']}',
                  unit: 'minutes',
                  icon: Icons.timer_rounded,
                  color: const Color(0xFFB6FF3B),
                  fullWidth: true,
                ),
                const SizedBox(height: 24),
                Text(
                  'Quick Actions',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        title: 'Goals',
                        subtitle: 'Daily targets',
                        icon: Icons.flag_rounded,
                        color: const Color(0xFF00C2FF),
                        onTap: () => Navigator.pushNamed(context, '/goals'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _QuickActionCard(
                        title: 'Nutrition',
                        subtitle: 'Macros & fuel',
                        icon: Icons.restaurant_rounded,
                        color: const Color(0xFFB6FF3B),
                        onTap: () => Navigator.pushNamed(context, '/nutrition'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Last 7 Days Activity',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: _buildWeeklyChart(weeklyStats),
                ),
                const SizedBox(height: 24),
                Text(
                  'Duration Flow',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 180,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: _buildDurationLine(weeklyStats),
                ),
                const SizedBox(height: 24),
                Text(
                  'Weekly Steps Trend',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 180,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: _buildStepsLine(weeklyStats),
                ),
                const SizedBox(height: 24),
                _TipCard(
                  title: 'Coach Tip',
                  message: 'Pair a short walk after meals with hydration to boost recovery and energy.',
                  primaryLabel: 'Log Workout',
                  secondaryLabel: 'View History',
                  onPrimary: () => Navigator.pushNamed(context, '/add_activity'),
                  onSecondary: () => Navigator.pushNamed(context, '/history'),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.pushNamed(context, '/add_activity');
          _fetchDashboardData();
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Activity'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildAnimatedMetricCard({
    required int index,
    required String title,
    required String value,
    required String unit,
    required IconData icon,
    required Color color,
    bool fullWidth = false,
  }) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (index * 120)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, anim, child) => Opacity(
        opacity: anim,
        child: Transform.translate(offset: Offset(0, 18 * (1 - anim)), child: child),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                if (fullWidth) Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey[400]),
              ],
            ),
            const SizedBox(height: 20),
            Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.black87),
                ),
                const SizedBox(width: 4),
                Text(unit, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyChart(List<Map<String, dynamic>> weeklyStats) {
    if (weeklyStats.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text("No data for this week yet.")),
      );
    }

    List<BarChartGroupData> barGroups = [];
    double maxCalories = 500;
    for (var stat in weeklyStats) {
      final calories = (stat['calories'] ?? 0).toDouble();
      if (calories > maxCalories) maxCalories = calories + 100;
    }

    for (int i = 0; i < weeklyStats.length; i++) {
      try {
        final double calories = (weeklyStats[i]['calories'] ?? 0).toDouble();
        barGroups.add(
          BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: calories,
                color: Theme.of(context).colorScheme.primary,
                width: 14,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: maxCalories,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
                ),
              )
            ],
          ),
        );
      } catch (e) {
        /* ignore */
      }
    }

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          barGroups: barGroups,
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < weeklyStats.length) {
                    final dateStr = weeklyStats[value.toInt()]['date'] as String;
                    return Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: Text(
                        dateStr.split('-').last,
                        style: TextStyle(fontSize: 10, color: Colors.grey[500], fontWeight: FontWeight.bold),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDurationLine(List<Map<String, dynamic>> weeklyStats) {
    if (weeklyStats.isEmpty) {
      return const Center(child: Text('No duration data yet.'));
    }

    final spots = <FlSpot>[];
    for (int i = 0; i < weeklyStats.length; i++) {
      final minutes = (weeklyStats[i]['duration'] ?? 0).toDouble();
      spots.add(FlSpot(i.toDouble(), minutes));
    }

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFF00C2FF),
            barWidth: 4,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF00C2FF).withOpacity(0.25),
                  const Color(0xFF00C2FF).withOpacity(0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepsLine(List<Map<String, dynamic>> weeklyStats) {
    if (weeklyStats.isEmpty) {
      return const Center(child: Text('No steps data yet.'));
    }

    final spots = <FlSpot>[];
    for (int i = 0; i < weeklyStats.length; i++) {
      final steps = (weeklyStats[i]['steps'] ?? 0).toDouble();
      spots.add(FlSpot(i.toDouble(), steps));
    }

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFFFF6B3D),
            barWidth: 4,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFF6B3D).withOpacity(0.25),
                  const Color(0xFFFF6B3D).withOpacity(0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final String title;
  final String message;
  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;

  const _TipCard({
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onPrimary,
    required this.onSecondary,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(message, style: TextStyle(color: Colors.white.withOpacity(0.75))),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onPrimary,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB6FF3B),
                    foregroundColor: const Color(0xFF0B1F2A),
                  ),
                  child: Text(primaryLabel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: onSecondary,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white.withOpacity(0.6)),
                  ),
                  child: Text(secondaryLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 6)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 14),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
