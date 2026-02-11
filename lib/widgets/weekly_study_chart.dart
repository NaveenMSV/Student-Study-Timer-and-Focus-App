import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../utils/stats_service.dart';

class WeeklyStudyChart extends StatefulWidget {
  const WeeklyStudyChart({super.key});

  @override
  State<WeeklyStudyChart> createState() => _WeeklyStudyChartState();
}

class _WeeklyStudyChartState extends State<WeeklyStudyChart> {
  int currentWeek = 0; // 0 = current week (future extension ready)
  int? touchedIndex;

  List<int> weeklyMinutes = List.generate(7, (_) => 0);
  bool loading = true;

  final days = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _loadWeeklyData();
  }

  Future<void> _loadWeeklyData() async {
    final data = await StatsService.getWeeklyMinutes();
    setState(() {
      weeklyMinutes = data;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    // minutes → hours
    final List<double> data =
    weeklyMinutes.map((m) => m / 60.0).toList();

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // 🔹 Arrows (future multi-week ready)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, size: 18),
                color: Colors.white.withOpacity(0.4),
                onPressed: null, // 🔒 disabled (future extension)
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, size: 18),
                color: Colors.white.withOpacity(0.4),
                onPressed: null,
              ),
            ],
          ),

          const SizedBox(height: 6),

          // 🔹 Graph
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    tooltipBgColor: Colors.black87,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '${rod.toY.toStringAsFixed(1)} hrs',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                  touchCallback: (event, response) {
                    setState(() {
                      if (response != null &&
                          response.spot != null &&
                          event.isInterestedForInteractions) {
                        touchedIndex =
                            response.spot!.touchedBarGroupIndex;
                      } else {
                        touchedIndex = null;
                      }
                    });
                  },
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            days[value.toInt()],
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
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
                        width: isTouched ? 20 : 16,
                        borderRadius: BorderRadius.circular(6),
                        color: isTouched
                            ? Colors.amberAccent
                            : Colors.white,
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
