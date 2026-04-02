import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../utils/stats_service.dart';

class WeeklyStudyChart extends StatefulWidget {
  const WeeklyStudyChart({super.key});

  @override
  State<WeeklyStudyChart> createState() => _WeeklyStudyChartState();
}

class _WeeklyStudyChartState extends State<WeeklyStudyChart> {
  int? touchedIndex;
  int weekOffset = 0; // 0 = current week, -1 = last week, etc.

  List<int> weeklyMinutes = List.generate(7, (_) => 0);
  bool loading = true;

  final days = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _loadWeeklyData();
  }

  Future<void> _loadWeeklyData() async {
    if (!mounted) return;
    setState(() => loading = true);
    final data = await StatsService.getWeeklyMinutes(weekOffset: weekOffset);
    if (mounted) {
      setState(() {
        weeklyMinutes = data;
        loading = false;
      });
    }
  }

  // 🔹 AI Insight Logic
  String _generateInsight(List<int> weeklyMinutes) {
    int maxVal = -1;
    int minVal = 999999;
    int maxIndex = 0;
    int minIndex = 0;
    int total = 0;
    int activeDays = 0;

    for (int i = 0; i < weeklyMinutes.length; i++) {
      total += weeklyMinutes[i];
      if (weeklyMinutes[i] > 0) {
        activeDays++;
        if (weeklyMinutes[i] > maxVal) {
          maxVal = weeklyMinutes[i];
          maxIndex = i;
        }
        if (weeklyMinutes[i] < minVal) {
          minVal = weeklyMinutes[i];
          minIndex = i;
        }
      }
    }

    if (total == 0) return "Start your first study session to get AI insights! 🚀";

    // Consistency check
    double avg = total / activeDays;
    bool isConsistent = true;
    for (int m in weeklyMinutes) {
      if (m > 0 && (m - avg).abs() > 30) {
        isConsistent = false;
        break;
      }
    }

    if (isConsistent && activeDays >= 4) {
      return "You're doing great! Keep your streak going 🔥";
    }

    if (maxVal > avg * 1.4) {
      return "You are most productive on ${days[maxIndex]}. Plan tough subjects then.";
    }

    return "You study less on ${days[minIndex]}. Try adding at least 20 minutes.";
  }

  // 🔹 Helper function to format hours into readable time
  String _formatMinutes(double hours) {
    int totalMinutes = (hours * 60).round();
    if (totalMinutes == 0) return '0 mins';

    int h = totalMinutes ~/ 60;
    int m = totalMinutes % 60;

    if (h > 0 && m > 0) {
      return '$h hr $m mins';
    } else if (h > 0) {
      return '$h hr';
    } else {
      return '$m mins';
    }
  }

  @override
  Widget build(BuildContext context) {
    // minutes → hours
    final List<double> data = weeklyMinutes.map((m) => m / 60.0).toList();
    final maxHours = data.isEmpty ? 1.0 : data.reduce((a, b) => a > b ? a : b) + 0.5;

    return Column(
      children: [
        // 🔹 Header with Navigation
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                weekOffset == 0 ? "This Week" : (weekOffset == -1 ? "Last Week" : "Week $weekOffset"),
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded, size: 20),
                    color: Colors.white,
                    onPressed: () {
                      setState(() => weekOffset--);
                      _loadWeeklyData();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded, size: 20),
                    color: weekOffset >= 0 ? Colors.white24 : Colors.white,
                    onPressed: weekOffset >= 0 ? null : () {
                      setState(() => weekOffset++);
                      _loadWeeklyData();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),

        // 🔹 Graph
        Expanded(
          child: loading
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70))
          : Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: BarChart(
              BarChartData(
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    tooltipBgColor: Colors.black.withOpacity(0.8),
                    tooltipRoundedRadius: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        _formatMinutes(rod.toY),
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                  touchCallback: (event, response) {
                    if (mounted) {
                      setState(() {
                        if (response != null &&
                            response.spot != null &&
                            event.isInterestedForInteractions) {
                          touchedIndex = response.spot!.touchedBarGroupIndex;
                        } else {
                          touchedIndex = null;
                        }
                      });
                    }
                  },
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            days[value.toInt()],
                            style: TextStyle(
                              color: value.toInt() == touchedIndex
                                  ? Colors.white
                                  : Colors.white38,
                              fontSize: 11,
                              fontWeight: value.toInt() == touchedIndex
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(7, (i) {
                  final isTouched = i == touchedIndex;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: data[i],
                        width: 14,
                        borderRadius: BorderRadius.circular(4),
                        color: isTouched ? Colors.white : Colors.white.withOpacity(0.2),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: maxHours,
                          color: Colors.white.withOpacity(0.03),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ),

        // 🔹 AI Insight Section
        if (!loading)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome, color: Colors.white70, size: 14),
                    SizedBox(width: 6),
                    Text(
                      "AI INSIGHT",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _generateInsight(weeklyMinutes),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
