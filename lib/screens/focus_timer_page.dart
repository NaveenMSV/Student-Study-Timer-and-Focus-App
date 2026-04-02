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

  int studiedSeconds = 0;
  int pauseCount = 0;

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
    NotificationService.cancelFocusTimer();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!isBreak) {
      if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
        // Requirement 1: Pause timer when app goes to background
        if (!isPaused) {
          setState(() {
            isPaused = true;
            pauseCount++;
          });
        }
      } else if (state == AppLifecycleState.resumed) {
        // Requirement 2: Show Snackbar when user returns
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("⚠️ You left focus mode. Tap Resume to continue"),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 3),
          ),
        );
      }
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

    NotificationService.showFocusTimer(
      remainingTime: _format(currentSessionSeconds),
      isBreak: isBreak,
    );

    timer = Timer.periodic(const Duration(seconds: 1), (_) async {

      if (isPaused) return;

      if (mounted) {
        setState(() {
          currentSessionSeconds--;
          if (!isBreak) {
            totalRemainingSeconds--;
            studiedSeconds++;
          }
        });
      }

      if (currentSessionSeconds % 10 == 0) {
        await NotificationService.showFocusTimer(
          remainingTime: _format(currentSessionSeconds),
          isBreak: isBreak,
        );
      }

      if (!isBreak && studiedSeconds > 0 && studiedSeconds % 300 == 0) {
        _showMotivation();
      }

      if (currentSessionSeconds <= 0) {

        timer?.cancel();

        if (isBreak) {
          if (totalRemainingSeconds > 0) {
            _startStudy();
          } else {
            _finishSession();
          }
        } else {
          if (totalRemainingSeconds > 0) {
            _startBreak();
          } else {
            _finishSession();
          }
        }
      }

    });

  }

  // Helper to handle session completion
  Future<void> _finishSession() async {
    final minutes = studiedSeconds ~/ 60;

    int score = 100 - (pauseCount * 10);
    if (score < 50) score = 50;

    String performance;
    Color performanceColor;
    if (score >= 90) {
      performance = "Excellent 🔥";
      performanceColor = Colors.green;
    } else if (score >= 70) {
      performance = "Good 👍";
      performanceColor = Colors.orange;
    } else {
      performance = "Needs Improvement";
      performanceColor = Colors.red;
    }

    await StatsService.addStudyMinutes(minutes);
    await NotificationService.cancelFocusTimer();

    if (!mounted) return;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text("Session Completed 🎉", textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Divider(),
              const SizedBox(height: 10),
              _scoreRow("Studied", "$minutes mins"),
              const SizedBox(height: 8),
              _scoreRow("Pauses", "$pauseCount"),
              const SizedBox(height: 16),
              const Text(
                "Focus Score",
                style: TextStyle(fontWeight: FontWeight.w500, color: Colors.black54),
              ),
              Text(
                "$score%",
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: performanceColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                performance,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: performanceColor,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Awesome!"),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Widget _scoreRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.black87)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  // ---------------- MOTIVATION ----------------

  void _showMotivation() {

    setState(() {

      motivationText =
      _motivations[DateTime.now().millisecondsSinceEpoch %
          _motivations.length];

    });

    Future.delayed(const Duration(seconds: 3), () {

      if (mounted) {
        setState(() => motivationText = null);
      }

    });

  }

  // ---------------- FORMAT ----------------

  String _format(int sec) {

    final m = (sec ~/ 60).toString().padLeft(2, '0');

    final s = (sec % 60).toString().padLeft(2, '0');

    return "$m:$s";

  }

  // ---------------- UI ----------------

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
          timer?.cancel();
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

              crossAxisAlignment: CrossAxisAlignment.center,

              children: [

                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shield, color: Colors.white70, size: 18),
                    SizedBox(width: 6),
                    Text(
                      "Focus Guard ON 🔒",
                      style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),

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
                    setState(() {
                      isPaused = !isPaused;
                      if (isPaused) pauseCount++;
                    });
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
