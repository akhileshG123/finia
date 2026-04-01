import 'package:hive/hive.dart';

part 'no_spend_challenge_model.g.dart';

/// TypeId: 2
@HiveType(typeId: 2)
class NoSpendChallengeModel extends HiveObject {
  @HiveField(0)
  final DateTime startDate;

  @HiveField(1)
  final int durationDays;

  @HiveField(2)
  final List<DateTime> spendDays; // days when an expense was logged

  @HiveField(3)
  bool isActive;

  NoSpendChallengeModel({
    required this.startDate,
    required this.durationDays,
    List<DateTime>? spendDays,
    this.isActive = true,
  }) : spendDays = spendDays ?? [];

  DateTime get endDate => startDate.add(Duration(days: durationDays));

  /// Returns the current streak count (consecutive no-spend days from start)
  int get currentStreak {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    int streak = 0;

    for (int i = 0; i < durationDays; i++) {
      final day = DateTime(
        startDate.year,
        startDate.month,
        startDate.day + i,
      );
      if (day.isAfter(today)) break;

      final dayOnly = DateTime(day.year, day.month, day.day);
      final hasSpent = spendDays.any((d) =>
          DateTime(d.year, d.month, d.day).isAtSameMomentAs(dayOnly));

      if (hasSpent) {
        // Reset streak on spend day
        streak = 0;
      } else {
        streak++;
      }
    }
    return streak;
  }

  /// Check if a specific day had spending
  bool hasSpentOnDay(DateTime date) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    return spendDays.any((d) =>
        DateTime(d.year, d.month, d.day).isAtSameMomentAs(dateOnly));
  }

  /// Check if a day falls within challenge range
  bool isDayInChallenge(DateTime date) {
    final dayOnly = DateTime(date.year, date.month, date.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    return !dayOnly.isBefore(start) && !dayOnly.isAfter(end);
  }

  bool get isCompleted {
    final now = DateTime.now();
    return now.isAfter(endDate);
  }
}
