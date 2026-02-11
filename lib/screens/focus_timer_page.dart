import 'dart:async';
import 'package:flutter/material.dart';
import 'package:study_focus/utils/stats_service.dart';
import 'package:study_focus/utils/notification_service.dart';

class FocusTimerPage extends StatefulWidget {
  final int studyMinutes;

  const FocusTimerPage({
    super.key,
    required this.studyMinutes,
  });

  @override
  State<FocusTimerPage> createState() => _FocusTimerPageState();
}

class _FocusTimerPageState extends State<FocusTimerPage>
    with WidgetsBindingObserver {
  static const int chunkMinutes = 30;
  static const int breakMinutes = 5;

  late int totalRemainingSeconds;
  late int currentSessionSeconds;

  bool isBreak = false;
  bool isPaused = false;
  Timer? timer;

  String? motivationText;

  // ✅ ONLY REAL STUDY TIME (seconds)
  int studiedSeconds = 0;

  final List<String> _motivations = [
    "🔥 Stay focused!",
    "💪 Don’t give up!",
    "📚 One step closer to success",
    "⏳ Discipline beats motivation",
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    totalRemainingSeconds = widget.studyMinutes * 60;
    _startStudy();
  }

  @override
  void dispose() {
    timer?.cancel();
    NotificationService.cancelFocusTimer(); // safety
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // 🔴 AUTO PAUSE (CALL / HOME / APP SWITCH)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      setState(() => isPaused = true);
    }
  }

  // ---------------- STUDY ----------------
  void _startStudy() {
    isBreak = false;

    final remainingMinutes = totalRemainingSeconds ~/ 60;
    final sessionMinutes =
    remainingMinutes >= chunkMinutes ? chunkMinutes : remainingMinutes;

    currentSessionSeconds = sessionMinutes * 60;
    _startTimer();
  }

  // ---------------- BREAK ----------------
  void _startBreak() {
    isBreak = true;
    currentSessionSeconds = breakMinutes * 60;
    _startTimer();
  }

  // ---------------- TIMER ----------------
  void _startTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (isPaused) return;

      setState(() {
        currentSessionSeconds--;

        if (!isBreak) {
          totalRemainingSeconds--;
          studiedSeconds++; // ✅ only study time
        }
      });

      // 🔔 LIVE NOTIFICATION
      await NotificationService.showFocusTimer(
        remainingTime: _format(currentSessionSeconds),
        isBreak: isBreak,
      );

      // motivation every 5 mins
      if (!isBreak && studiedSeconds > 0 && studiedSeconds % 300 == 0) {
        _showMotivation();
      }

      if (currentSessionSeconds <= 0) {
        timer?.cancel();

        if (isBreak) {
          if (totalRemainingSeconds > 0) {
            _startStudy();
          } else {
            final minutes = studiedSeconds ~/ 60;

            await StatsService.addStudyMinutes(minutes);
            await NotificationService.cancelFocusTimer();

            await NotificationService.show(
              title: "Focus completed 🎉",
              body: "You studied for $minutes minutes. Great job!",
            );

            if (mounted) Navigator.pop(context);
          }
        } else {
          _startBreak();
        }
      }
    });
  }

  // ---------------- MOTIVATION ----------------
  void _showMotivation() {
    setState(() {
      motivationText =
      _motivations[DateTime.now().millisecondsSinceEpoch %
          _motivations.length];
    });

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => motivationText = null);
    });
  }

  String _format(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final exit = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Focus Mode"),
            content: const Text(
              "Session running.\nDo you want to exit?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("No"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Yes"),
              ),
            ],
          ),
        );

        if (exit == true) {
          NotificationService.cancelFocusTimer();
        }

        return exit ?? false;
      },
      child: Scaffold(
        backgroundColor:
        isBreak ? Colors.green.shade500 : Colors.blue.shade700,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text("Focus Time"),
          centerTitle: true,
        ),
        body: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center, // ✅ FIX
              children: [
                Center(
                  child: Text(
                    _format(totalRemainingSeconds),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 64,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Session",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 20),
                Text(
                  isBreak
                      ? "Break : ${_format(currentSessionSeconds)}"
                      : "For Break : ${_format(currentSessionSeconds)}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {
                    setState(() => isPaused = !isPaused);
                  },
                  child: Text(isPaused ? "Resume" : "Pause"),
                ),
              ],
            ),

            if (motivationText != null)
              Positioned(
                bottom: 120,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    motivationText!,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
