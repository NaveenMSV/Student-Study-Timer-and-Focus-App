import 'package:flutter/material.dart';
import 'focus_timer_page.dart';
import '../utils/stats_service.dart';

class TimerSetupPage extends StatefulWidget {
  const TimerSetupPage({super.key});

  @override
  State<TimerSetupPage> createState() => _TimerSetupPageState();
}

class _TimerSetupPageState extends State<TimerSetupPage> {
  int selectedHours = 0;
  int selectedMinutes = 45;

  final List<int> hours = List.generate(7, (i) => i); // 0–6 hrs
  final List<int> minutes = List.generate(60, (i) => i); // 0–59 mins

  int get totalMinutes => (selectedHours * 60) + selectedMinutes;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6A5AE0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6A5AE0),
        elevation: 0,
        title: const Text("Set Focus Time"),
        centerTitle: true,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Select Study Duration",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 30),

          /// ⏰ DROPDOWNS (ALARM STYLE)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // HOURS
              Column(
                children: [
                  const Text("Hours",
                      style: TextStyle(color: Colors.white70)),
                  DropdownButton<int>(
                    value: selectedHours,
                    dropdownColor: const Color(0xFF6A5AE0),
                    items: hours
                        .map(
                          (h) => DropdownMenuItem(
                        value: h,
                        child: Text(
                          h.toString(),
                          style:
                          const TextStyle(color: Colors.white),
                        ),
                      ),
                    )
                        .toList(),
                    onChanged: (v) {
                      setState(() => selectedHours = v!);
                    },
                  ),
                ],
              ),

              const SizedBox(width: 30),

              // MINUTES
              Column(
                children: [
                  const Text("Minutes",
                      style: TextStyle(color: Colors.white70)),
                  DropdownButton<int>(
                    value: selectedMinutes,
                    dropdownColor: const Color(0xFF6A5AE0),
                    items: minutes
                        .map(
                          (m) => DropdownMenuItem(
                        value: m,
                        child: Text(
                          m.toString(),
                          style:
                          const TextStyle(color: Colors.white),
                        ),
                      ),
                    )
                        .toList(),
                    onChanged: (v) {
                      setState(() => selectedMinutes = v!);
                    },
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 30),

          /// ▶ START BUTTON
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF6A5AE0),
                  padding:
                  const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  if (totalMinutes < 45) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            "Minimum focus time is 45 minutes"),
                      ),
                    );
                    return;
                  }

                  // 🎯 Update cumulative daily goal
                  await StatsService.addTodayGoal(totalMinutes);

                  if (!mounted) return;

                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FocusTimerPage(
                        studyMinutes: totalMinutes,
                      ),
                    ),
                  );
                  
                  if (mounted) {
                    Navigator.pop(context);
                  }
                },
                child: const Text(
                  "Start Focus",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
