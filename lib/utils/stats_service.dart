import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class SessionHistory {
  final String date;
  final int minutes;
  final String type; // 'study' or 'break'
  final String time;

  SessionHistory({
    required this.date,
    required this.minutes,
    required this.type,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
        'date': date,
        'minutes': minutes,
        'type': type,
        'time': time,
      };

  factory SessionHistory.fromJson(Map<String, dynamic> json) => SessionHistory(
        date: json['date'],
        minutes: json['minutes'],
        type: json['type'],
        time: json['time'],
      );
}

class StatsService {
  static const String _totalMinutesKey = "total_study_minutes";
  static const String _streakKey = 'daily_streak';
  static const String _lastDateKey = 'last_study_date';
  static const String _historyKey = 'session_history';
  static const String _goalPrefix = 'daily_goal_';

  // ================================
  // HISTORY LOGIC
  // ================================

  static Future<void> saveSession(int minutes, String type) async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getStringList(_historyKey) ?? [];

    final now = DateTime.now();
    final session = SessionHistory(
      date: DateFormat('yyyy-MM-dd').format(now),
      minutes: minutes,
      type: type,
      time: DateFormat('hh:mm a').format(now),
    );

    historyJson.insert(0, jsonEncode(session.toJson())); // Newest first
    await prefs.setStringList(_historyKey, historyJson);
  }

  static Future<List<SessionHistory>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getStringList(_historyKey) ?? [];
    return historyJson
        .map((item) => SessionHistory.fromJson(jsonDecode(item)))
        .toList();
  }

  // ================================
  // TODAY GOAL LOGIC (With Daily Reset Support)
  // ================================

  static Future<int> getTodayGoal() async {
    final prefs = await SharedPreferences.getInstance();
    final key = _goalPrefix + DateFormat('yyyy-MM-dd').format(DateTime.now());
    return prefs.getInt(key) ?? 0;
  }

  static Future<void> addTodayGoal(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _goalPrefix + DateFormat('yyyy-MM-dd').format(DateTime.now());
    final currentGoal = prefs.getInt(key) ?? 0;
    await prefs.setInt(key, currentGoal + minutes);
  }

  // ================================
  // EXISTING LOGIC (UNCHANGED)
  // ================================

  static Future<void> addMinutes(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_totalMinutesKey) ?? 0;
    await prefs.setInt(_totalMinutesKey, current + minutes);
  }

  static Future<int> getTotalMinutes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_totalMinutesKey) ?? 0;
  }

  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_totalMinutesKey);
  }

  // ================================
  // TODAY + WEEKLY LOGIC (Daily Reset support)
  // ================================

  static Future<void> addStudyMinutes(int minutes) async {
    final prefs = await SharedPreferences.getInstance();

    // 🔹 TOTAL
    final total = prefs.getInt(_totalMinutesKey) ?? 0;
    await prefs.setInt(_totalMinutesKey, total + minutes);

    // 🔹 TODAY (Date-stamped key ensures daily reset)
    final todayKey = _todayKey();
    final todayMinutes = prefs.getInt(todayKey) ?? 0;
    final newTodayMinutes = todayMinutes + minutes;
    await prefs.setInt(todayKey, newTodayMinutes);

    // 🔹 WEEKLY (Mon–Sun)
    final weekKey = _getWeekKey(DateTime.now());
    final weekData =
        prefs.getStringList(weekKey) ?? List.generate(7, (_) => '0');

    final dayIndex = DateTime.now().weekday - 1;
    final currentDay = int.parse(weekData[dayIndex]);
    weekData[dayIndex] = (currentDay + minutes).toString();
    await prefs.setStringList(weekKey, weekData);

    // 🔹 SAVE TO HISTORY
    await saveSession(minutes, 'study');

    // 🔹 STREAK
    await _updateDailyStreak(newTodayMinutes);
  }

  static Future<List<int>> getWeeklyMinutes({int weekOffset = 0}) async {
    final prefs = await SharedPreferences.getInstance();
    final targetDate = DateTime.now().add(Duration(days: weekOffset * 7));
    final weekKey = _getWeekKey(targetDate);
    final data = prefs.getStringList(weekKey) ?? List.generate(7, (_) => '0');
    return data.map((e) => int.parse(e)).toList();
  }

  // ================================
  // 🔥 DAILY STREAK SYSTEM
  // ================================

  static Future<void> _updateDailyStreak(int todayMinutes) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final lastDate = prefs.getString(_lastDateKey);
    int streak = prefs.getInt(_streakKey) ?? 0;

    const int dailyGoalMinutes = 45;
    if (todayMinutes < dailyGoalMinutes) return;

    if (lastDate == null) {
      streak = 1;
    } else {
      final last = DateTime.parse(lastDate);
      final diff = DateTime.now().difference(last).inDays;
      if (diff == 1) {
        streak += 1;
      } else if (diff > 1) {
        streak = 1;
      }
    }

    await prefs.setString(_lastDateKey, today);
    await prefs.setInt(_streakKey, streak);
  }

  static Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_streakKey) ?? 0;
  }

  static Future<int> getTodayMinutes() async {
    final prefs = await SharedPreferences.getInstance();
    // Using date-stamped key ensures we only get minutes for "Today"
    return prefs.getInt(_todayKey()) ?? 0;
  }

  // ================================
  // HELPERS
  // ================================

  static String _todayKey() {
    return 'day_${DateFormat('yyyy-MM-dd').format(DateTime.now())}';
  }

  static String _getWeekKey(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final daysSinceStart = date.difference(firstDayOfYear).inDays;
    final weekOfYear = (daysSinceStart / 7).floor() + 1;
    return 'week_${date.year}_$weekOfYear';
  }
}
