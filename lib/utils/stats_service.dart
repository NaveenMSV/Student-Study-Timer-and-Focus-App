import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class StatsService {
  static const String _totalMinutesKey = "total_study_minutes";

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
  // TODAY + WEEKLY LOGIC (SAFE)
  // ================================

  static Future<void> addStudyMinutes(int minutes) async {
    final prefs = await SharedPreferences.getInstance();

    // 🔹 TOTAL
    final total = prefs.getInt(_totalMinutesKey) ?? 0;
    await prefs.setInt(_totalMinutesKey, total + minutes);

    // 🔹 TODAY
    final todayKey = _todayKey();
    final todayMinutes = prefs.getInt(todayKey) ?? 0;
    await prefs.setInt(todayKey, todayMinutes + minutes);

    // for StatsPage
    await prefs.setInt('todayStudyMinutes', todayMinutes + minutes);

    // 🔹 WEEKLY (Mon–Sun)
    final weekKey = _currentWeekKey();
    final weekData =
        prefs.getStringList(weekKey) ?? List.generate(7, (_) => '0');

    final dayIndex = DateTime.now().weekday - 1; // Mon = 0
    final currentDay = int.parse(weekData[dayIndex]);
    weekData[dayIndex] = (currentDay + minutes).toString();

    await prefs.setStringList(weekKey, weekData);
  }

  static Future<List<int>> getWeeklyMinutes() async {
    final prefs = await SharedPreferences.getInstance();
    final weekKey = _currentWeekKey();

    final data =
        prefs.getStringList(weekKey) ?? List.generate(7, (_) => '0');

    return data.map((e) => int.parse(e)).toList();
  }

  // ================================
  // 🔥 DAILY STREAK LOGIC (NEW)
  // ================================

  static const String _streakKey = 'daily_streak';
  static const String _lastDateKey = 'last_study_date';

  /// Call this AFTER addStudyMinutes()
  static Future<int> updateDailyStreak(int todayMinutes) async {
    final prefs = await SharedPreferences.getInstance();

    final today =
    DateTime.now().toIso8601String().substring(0, 10); // yyyy-MM-dd

    final lastDate = prefs.getString(_lastDateKey);
    int streak = prefs.getInt(_streakKey) ?? 0;

    // 🎯 DAILY GOAL (change if needed)
    const int dailyGoalMinutes = 45;

    if (todayMinutes < dailyGoalMinutes) {
      return streak; // ❌ goal not reached
    }

    if (lastDate == null) {
      streak = 1;
    } else {
      final last = DateTime.parse(lastDate);
      final diff = DateTime.now().difference(last).inDays;

      if (diff == 1) {
        streak += 1; // 🔥 continue
      } else if (diff > 1) {
        streak = 1; // ❌ broken → reset
      }
    }

    await prefs.setString(_lastDateKey, today);
    await prefs.setInt(_streakKey, streak);

    return streak;
  }

  static Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_streakKey) ?? 0;
  }

  // ================================
  // HELPERS
  // ================================

  static String _todayKey() {
    return 'day_${DateFormat('yyyy-MM-dd').format(DateTime.now())}';
  }

  // 🔥 FIXED – SAFE WEEK KEY (NO intl week parsing)
  static String _currentWeekKey() {
    final now = DateTime.now();
    final firstDayOfYear = DateTime(now.year, 1, 1);
    final daysSinceStart = now.difference(firstDayOfYear).inDays;
    final weekOfYear = (daysSinceStart / 7).floor() + 1;

    return 'week_${now.year}_$weekOfYear';
  }
}
