import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  int totalMinutes = 0;
  int todayMinutes = 0;

  // 🔹 Selected date stats
  DateTime selectedDate = DateTime.now();
  int selectedDateMinutes = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
    _loadSelectedDate(DateTime.now());
  }

  Future<void> _loadStats() async {
    final prefs = await SharedPreferences.getInstance();

    final total =
        prefs.getInt('total_study_minutes') ??
            prefs.getInt('totalStudyMinutes') ??
            0;

    final today = prefs.getInt('todayStudyMinutes') ?? 0;

    setState(() {
      totalMinutes = total;
      todayMinutes = today;
    });
  }

  // ✅ REAL DATE-WISE DATA (NO DUMMY)
  Future<void> _loadSelectedDate(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'day_${DateFormat('yyyy-MM-dd').format(date)}';

    final minutes = prefs.getInt(key) ?? 0;

    setState(() {
      selectedDate = date;
      selectedDateMinutes = minutes;
    });
  }

  // 🔹 Calendar picker
  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      _loadSelectedDate(picked);
    }
  }

  String _format(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return "${h}h ${m}m";
  }

  String _formatDate(DateTime d) {
    return "${d.day}/${d.month}/${d.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6A5AE0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6A5AE0),
        elevation: 0,
        title: const Text("Study Stats"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 🔹 Today's Study
            _statCard(
              title: "Today's Study",
              value: _format(todayMinutes),
              icon: Icons.calendar_today,
              onIconTap: () => _pickDate(context),
            ),

            const SizedBox(height: 20),

            // 🔹 Total study time
            _statCard(
              title: "Total Study Time",
              value: _format(totalMinutes),
              icon: Icons.bar_chart,
            ),

            const SizedBox(height: 30),

            // 🔹 Selected date info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Selected Date",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatDate(selectedDate),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    selectedDateMinutes == 0
                        ? "Study Time: 0h 0m"
                        : "Study Time: ${_format(selectedDateMinutes)}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    VoidCallback? onIconTap,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onIconTap,
            child: CircleAvatar(
              radius: 28,
              backgroundColor: const Color(0xFF6A5AE0),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
