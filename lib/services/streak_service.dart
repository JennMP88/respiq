import 'package:shared_preferences/shared_preferences.dart';

class StreakState {
  final int currentStreak;
  final int bestStreak;
  final String? lastActiveDate;

  const StreakState({
    required this.currentStreak,
    required this.bestStreak,
    this.lastActiveDate,
  });
}

class StreakService {
  static const _currentKey = 'respiq_streak_days';
  static const _bestKey = 'respiq_best_streak_days';
  static const _lastDateKey = 'respiq_last_active_date';

  String _dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<StreakState> loadStreak({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime(
      (now ?? DateTime.now()).year,
      (now ?? DateTime.now()).month,
      (now ?? DateTime.now()).day,
    );
    final todayKey = _dateKey(today);
    final yesterdayKey = _dateKey(today.subtract(const Duration(days: 1)));

    var current = prefs.getInt(_currentKey) ?? 0;
    final best = prefs.getInt(_bestKey) ?? current;
    final lastDate = prefs.getString(_lastDateKey);

    // If the user missed yesterday (and wasn't active today), expire the active streak on read.
    if (lastDate != null && lastDate != todayKey && lastDate != yesterdayKey) {
      current = 0;
      await prefs.setInt(_currentKey, 0);
    }

    return StreakState(
      currentStreak: current,
      bestStreak: best,
      lastActiveDate: lastDate,
    );
  }

  Future<StreakState> recordActivity({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime(
      (now ?? DateTime.now()).year,
      (now ?? DateTime.now()).month,
      (now ?? DateTime.now()).day,
    );
    final todayKey = _dateKey(today);
    final yesterdayKey = _dateKey(today.subtract(const Duration(days: 1)));

    final prevCurrent = prefs.getInt(_currentKey) ?? 0;
    final prevBest = prefs.getInt(_bestKey) ?? prevCurrent;
    final lastDate = prefs.getString(_lastDateKey);

    if (lastDate == todayKey) {
      return StreakState(
        currentStreak: prevCurrent == 0 ? 1 : prevCurrent,
        bestStreak: prevBest,
        lastActiveDate: lastDate,
      );
    }

    final nextCurrent = (lastDate == yesterdayKey) ? prevCurrent + 1 : 1;
    final nextBest = nextCurrent > prevBest ? nextCurrent : prevBest;

    await prefs.setInt(_currentKey, nextCurrent);
    await prefs.setInt(_bestKey, nextBest);
    await prefs.setString(_lastDateKey, todayKey);

    return StreakState(
      currentStreak: nextCurrent,
      bestStreak: nextBest,
      lastActiveDate: todayKey,
    );
  }
}
