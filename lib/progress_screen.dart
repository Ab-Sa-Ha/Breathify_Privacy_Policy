import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';

// High Contrast Color Palette
class AppColors {
  static const purple = Color(0xFF6B4CE6);
  static const mintGreen = Color(0xFF00C9A7);
  static const darkPurple = Color(0xFF5035B8);
  static const teal = Color(0xFF00B8A0);
  static const accent = Color(0xFFFF6B9D);
  static const softBlue = Color(0xFF7DD3FC);
  static const paleBlue = Color(0xFFBAE6FD);
  static const lavender = Color(0xFFA78BFA);
  static const white = Color(0xFFFFFFFF);
  static const lightGray = Color(0xFFF5F7FA);
  static const cardBg = Color(0xFFFFFFFF);
  static const border = Color(0xFFE5E8ED);
  static const textPrimary = Color(0xFF1A1D29);
  static const textSecondary = Color(0xFF6B7280);
  static const textTertiary = Color(0xFF9CA3AF);
}

class ProgressScreen extends StatefulWidget {
  final bool isDarkMode;

  const ProgressScreen({super.key, required this.isDarkMode});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  Map<String, dynamic> _progressData = {};
  int _totalSessions = 0;
  int _totalMinutes = 0;
  int _currentStreak = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    setState(() {
      _isLoading = true;
    });

    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString('breathing_progress');
    
    if (savedData != null) {
      try {
        final data = json.decode(savedData);
        setState(() {
          _progressData = Map<String, dynamic>.from(data);
          _calculateStats();
          _isLoading = false;
        });
        debugPrint('✅ Progress loaded: ${_progressData.length} days');
      } catch (e) {
        debugPrint('❌ Error loading progress: $e');
        setState(() {
          _progressData = {};
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _progressData = {};
        _isLoading = false;
      });
      debugPrint('ℹ️ No progress data found');
    }
  }

  void _calculateStats() {
    _totalSessions = 0;
    _totalMinutes = 0;
    
    _progressData.forEach((date, data) {
      _totalSessions += (data['sessions'] as int?) ?? 0;
      _totalMinutes += (data['minutes'] as int?) ?? 0;
    });
    
    _calculateStreak();
  }

  void _calculateStreak() {
    _currentStreak = 0;
    final now = DateTime.now();
    
    for (int i = 0; i < 365; i++) {
      final date = now.subtract(Duration(days: i));
      final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      
      if (_progressData.containsKey(dateKey)) {
        _currentStreak++;
      } else {
        break;
      }
    }
  }

  List<FlSpot> _getChartData() {
    final spots = <FlSpot>[];
    final now = DateTime.now();
    
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      
      final minutes = _progressData[dateKey]?['minutes'] ?? 0;
      spots.add(FlSpot((6 - i).toDouble(), minutes.toDouble()));
    }
    
    return spots;
  }

  List<BarChartGroupData> _getBarChartData() {
    final bars = <BarChartGroupData>[];
    final now = DateTime.now();
    
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      
      final sessions = _progressData[dateKey]?['sessions'] ?? 0;
      
      bars.add(
        BarChartGroupData(
          x: 6 - i,
          barRods: [
            BarChartRodData(
              toY: sessions.toDouble(),
              color: AppColors.mintGreen,
              width: 20,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              gradient: LinearGradient(
                colors: [AppColors.mintGreen, AppColors.teal],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
            ),
          ],
        ),
      );
    }
    
    return bars;
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = widget.isDarkMode ? const Color(0xFF1A1625) : AppColors.lightGray;
    final cardColor = widget.isDarkMode ? const Color(0xFF2A2438) : AppColors.cardBg;
    final textColor = widget.isDarkMode ? Colors.white : AppColors.textPrimary;
    final subtitleColor = widget.isDarkMode ? Colors.white70 : AppColors.textSecondary;

    return Container(
      color: backgroundColor,
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadProgress,
          color: AppColors.mintGreen,
          child: _isLoading
              ? Center(
                  child: CircularProgressIndicator(
                    color: AppColors.mintGreen,
                  ),
                )
              : CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Text(
                            //   'Your Progress',
                            //   style: TextStyle(
                            //     fontSize: 32,
                            //     fontWeight: FontWeight.w700,
                            //     color: textColor,
                            //     letterSpacing: 1.2,
                            //   ),
                            // ),


                            ShaderMask(
  shaderCallback: (bounds) => LinearGradient(
    colors: [AppColors.purple, AppColors.mintGreen],
  ).createShader(bounds),
  child: const Text(
    'Your Progress',
    style: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      color: Colors.white, // ← Changed from textColor
      letterSpacing: 1.2,
    ),
  ),
),
                            const SizedBox(height: 8),
                            Text(
                              'Track your breathing journey',
                              style: TextStyle(
                                fontSize: 16,
                                color: subtitleColor,
                              ),
                            ),
                            const SizedBox(height: 24),
                            // Stats Cards
                            Row(
                              children: [
                                Expanded(
                                  child: _StatCard(
                                    title: 'Total Sessions',
                                    value: '$_totalSessions',
                                    icon: Icons.check_circle_rounded,
                                    color: AppColors.purple,
                                    isDarkMode: widget.isDarkMode,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _StatCard(
                                    title: 'Total Minutes',
                                    value: '$_totalMinutes',
                                    icon: Icons.timer_rounded,
                                    color: AppColors.mintGreen,
                                    isDarkMode: widget.isDarkMode,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _StatCard(
                                    title: 'Current Streak',
                                    value: '$_currentStreak day${_currentStreak != 1 ? 's' : ''}',
                                    icon: Icons.local_fire_department_rounded,
                                    color: AppColors.accent,
                                    isDarkMode: widget.isDarkMode,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _StatCard(
                                    title: 'Avg per Day',
                                    value: _progressData.isEmpty 
                                        ? '0' 
                                        : (_totalSessions / _progressData.length).toStringAsFixed(1),
                                    icon: Icons.trending_up_rounded,
                                    color: AppColors.softBlue,
                                    isDarkMode: widget.isDarkMode,
                                  ),
                                ),
                              ],
                            ),
                            
                            if (_progressData.isNotEmpty) ...[
                              const SizedBox(height: 24),
                              // Sessions Chart
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: cardColor,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: widget.isDarkMode 
                                        ? Colors.white.withValues(alpha: 0.1)
                                        : AppColors.border,
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: widget.isDarkMode ? 0.3 : 0.05),
                                      blurRadius: 20,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.bar_chart_rounded,
                                          color: AppColors.mintGreen,
                                          size: 24,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Sessions This Week',
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            color: textColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    SizedBox(
                                      height: 200,
                                      child: BarChart(
                                        BarChartData(
                                          alignment: BarChartAlignment.spaceAround,
                                          maxY: _getMaxYValue(),
                                          minY: 0,
                                          barTouchData: BarTouchData(
                                            enabled: true,
                                            touchTooltipData: BarTouchTooltipData(
                                              getTooltipColor: (group) => AppColors.purple.withValues(alpha: 0.8),
                                              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                                return BarTooltipItem(
                                                  '${rod.toY.round()} sessions',
                                                  const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                          titlesData: FlTitlesData(
                                            show: true,
                                            bottomTitles: AxisTitles(
                                              sideTitles: SideTitles(
                                                showTitles: true,
                                                getTitlesWidget: (value, meta) {
                                                  final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                                                  final now = DateTime.now();
                                                  final targetDate = now.subtract(Duration(days: 6 - value.toInt()));
                                                  final dayName = days[targetDate.weekday - 1];
                                                  
                                                  return Padding(
                                                    padding: const EdgeInsets.only(top: 8),
                                                    child: Text(
                                                      dayName,
                                                      style: TextStyle(
                                                        color: subtitleColor,
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                            leftTitles: AxisTitles(
                                              sideTitles: SideTitles(
                                                showTitles: true,
                                                reservedSize: 40,
                                                getTitlesWidget: (value, meta) {
                                                  return Text(
                                                    value.toInt().toString(),
                                                    style: TextStyle(
                                                      color: subtitleColor,
                                                      fontSize: 12,
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                            topTitles: const AxisTitles(
                                              sideTitles: SideTitles(showTitles: false),
                                            ),
                                            rightTitles: const AxisTitles(
                                              sideTitles: SideTitles(showTitles: false),
                                            ),
                                          ),
                                          gridData: FlGridData(
                                            show: true,
                                            drawVerticalLine: false,
                                            horizontalInterval: 1,
                                            getDrawingHorizontalLine: (value) {
                                              return FlLine(
                                                color: widget.isDarkMode
                                                    ? Colors.white.withValues(alpha: 0.1)
                                                    : AppColors.border,
                                                strokeWidth: 1,
                                              );
                                            },
                                          ),
                                          borderData: FlBorderData(show: false),
                                          barGroups: _getBarChartData(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Minutes Chart
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: cardColor,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: widget.isDarkMode 
                                        ? Colors.white.withValues(alpha: 0.1)
                                        : AppColors.border,
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: widget.isDarkMode ? 0.3 : 0.05),
                                      blurRadius: 20,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.show_chart_rounded,
                                          color: AppColors.purple,
                                          size: 24,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Minutes This Week',
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            color: textColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    SizedBox(
                                      height: 200,
                                      child: LineChart(
                                        LineChartData(
                                          gridData: FlGridData(
                                            show: true,
                                            drawVerticalLine: false,
                                            horizontalInterval: _getMinutesInterval(),
                                            getDrawingHorizontalLine: (value) {
                                              return FlLine(
                                                color: widget.isDarkMode
                                                    ? Colors.white.withValues(alpha: 0.1)
                                                    : AppColors.border,
                                                strokeWidth: 1,
                                              );
                                            },
                                          ),
                                          titlesData: FlTitlesData(
                                            show: true,
                                            bottomTitles: AxisTitles(
                                              sideTitles: SideTitles(
                                                showTitles: true,
                                                getTitlesWidget: (value, meta) {
                                                  final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                                                  final now = DateTime.now();
                                                  final targetDate = now.subtract(Duration(days: 6 - value.toInt()));
                                                  final dayName = days[targetDate.weekday - 1];
                                                  
                                                  return Padding(
                                                    padding: const EdgeInsets.only(top: 8),
                                                    child: Text(
                                                      dayName,
                                                      style: TextStyle(
                                                        color: subtitleColor,
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                            leftTitles: AxisTitles(
                                              sideTitles: SideTitles(
                                                showTitles: true,
                                                reservedSize: 40,
                                                getTitlesWidget: (value, meta) {
                                                  return Text(
                                                    '${value.toInt()}m',
                                                    style: TextStyle(
                                                      color: subtitleColor,
                                                      fontSize: 12,
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                            topTitles: const AxisTitles(
                                              sideTitles: SideTitles(showTitles: false),
                                            ),
                                            rightTitles: const AxisTitles(
                                              sideTitles: SideTitles(showTitles: false),
                                            ),
                                          ),
                                          borderData: FlBorderData(show: false),
                                          lineBarsData: [
                                            LineChartBarData(
                                              spots: _getChartData(),
                                              isCurved: true,
                                              color: AppColors.purple,
                                              barWidth: 3,
                                              isStrokeCapRound: true,
                                              dotData: FlDotData(
                                                show: true,
                                                getDotPainter: (spot, percent, barData, index) {
                                                  return FlDotCirclePainter(
                                                    radius: 4,
                                                    color: AppColors.purple,
                                                    strokeWidth: 2,
                                                    strokeColor: Colors.white,
                                                  );
                                                },
                                              ),
                                              belowBarData: BarAreaData(
                                                show: true,
                                                gradient: LinearGradient(
                                                  colors: [
                                                    AppColors.purple.withValues(alpha: 0.3),
                                                    AppColors.purple.withValues(alpha: 0.05),
                                                  ],
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                ),
                                              ),
                                            ),
                                          ],
                                          lineTouchData: LineTouchData(
                                            touchTooltipData: LineTouchTooltipData(
                                              getTooltipColor: (touchedSpot) => AppColors.purple.withValues(alpha: 0.8),
                                              getTooltipItems: (touchedSpots) {
                                                return touchedSpots.map((spot) {
                                                  return LineTooltipItem(
                                                    '${spot.y.toInt()} min',
                                                    const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  );
                                                }).toList();
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            
                            const SizedBox(height: 24),
                            // Recent Activity
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: widget.isDarkMode 
                                      ? Colors.white.withValues(alpha: 0.1)
                                      : AppColors.border,
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: widget.isDarkMode ? 0.3 : 0.05),
                                    blurRadius: 20,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.history_rounded,
                                        color: AppColors.mintGreen,
                                        size: 24,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Recent Activity',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                          color: textColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  if (_progressData.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 32),
                                      child: Center(
                                        child: Column(
                                          children: [
                                            Icon(
                                              Icons.spa_rounded,
                                              size: 48,
                                              color: subtitleColor,
                                            ),
                                            const SizedBox(height: 16),
                                            Text(
                                              'No sessions yet',
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w600,
                                                color: textColor,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              'Complete your first breathing session\nto see your progress here',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: subtitleColor,
                                                height: 1.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  else
                                    ..._buildRecentActivity(textColor, subtitleColor),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  double _getMaxYValue() {
    final bars = _getBarChartData();
    if (bars.isEmpty) return 5;
    final maxValue = bars.map((e) => e.barRods.first.toY).reduce((a, b) => a > b ? a : b);
    return (maxValue + 2).ceilToDouble();
  }

  double _getMinutesInterval() {
    final spots = _getChartData();
    if (spots.isEmpty) return 5;
    final maxValue = spots.map((e) => e.y).reduce((a, b) => a > b ? a : b);
    if (maxValue <= 10) return 2;
    if (maxValue <= 30) return 5;
    if (maxValue <= 60) return 10;
    return 20;
  }

  List<Widget> _buildRecentActivity(Color textColor, Color subtitleColor) {
    final sortedDates = _progressData.keys.toList()
      ..sort((a, b) => b.compareTo(a));
    
    return sortedDates.take(10).map((date) {
      final data = _progressData[date];
      final sessions = data['sessions'] ?? 0;
      final minutes = data['minutes'] ?? 0;
      
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: widget.isDarkMode 
              ? Colors.white.withValues(alpha: 0.05)
              : AppColors.lightGray,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.mintGreen.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.calendar_today_rounded,
                color: AppColors.mintGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatDate(date),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$sessions session${sessions != 1 ? 's' : ''} • $minutes min',
                    style: TextStyle(
                      fontSize: 14,
                      color: subtitleColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.check_circle_rounded,
              color: AppColors.mintGreen,
              size: 24,
            ),
          ],
        ),
      );
    }).toList();
  }

  String _formatDate(String dateKey) {
    try {
      final parts = dateKey.split('-');
      final date = DateTime(
        int.parse(parts[0]), 
        int.parse(parts[1]), 
        int.parse(parts[2])
      );
      final now = DateTime.now();
      
      if (date.year == now.year && date.month == now.month && date.day == now.day) {
        return 'Today';
      } else if (date.year == now.year && date.month == now.month && date.day == now.day - 1) {
        return 'Yesterday';
      }
      
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 
                      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (e) {
      return dateKey;
    }
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDarkMode;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = isDarkMode ? const Color(0xFF2A2438) : AppColors.cardBg;
    final textColor = isDarkMode ? Colors.white : AppColors.textPrimary;
    final subtextColor = isDarkMode ? Colors.white70 : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDarkMode 
              ? Colors.white.withValues(alpha: 0.1)
              : AppColors.border,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDarkMode ? 0.3 : 0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: subtextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}