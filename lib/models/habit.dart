import 'dart:convert';

class Habit {
  final String id;
  final String title;
  final List<DateTime> completedDates;
  final DateTime createdAt;

  Habit({
    required this.id,
    required this.title,
    required this.completedDates,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'completedDates': completedDates.map((e) => e.toIso8601String()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'],
      title: map['title'],
      completedDates: List<DateTime>.from(
        map['completedDates']?.map((x) => DateTime.parse(x)) ?? [],
      ),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  String toJson() => json.encode(toMap());

  factory Habit.fromJson(String source) => Habit.fromMap(json.decode(source));

  bool isCompletedOn(DateTime date) {
    return completedDates.any(
      (d) => d.year == date.year && d.month == date.month && d.day == date.day,
    );
  }

  bool get isCompletedToday => isCompletedOn(DateTime.now());

  int get currentStreak {
    int streak = 0;
    final today = DateTime.now();
    // Check if completed today
    if (isCompletedOn(today)) {
      streak++;
    }

    // Check previous days
    DateTime checkDate = today.subtract(const Duration(days: 1));
    while (isCompletedOn(checkDate)) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get longestStreak {
    if (completedDates.isEmpty) return 0;

    final sortedDates = List<DateTime>.from(completedDates)
      ..sort((a, b) => a.compareTo(b));

    int maxStreak = 0;
    int currentStreak = 0;

    for (int i = 0; i < sortedDates.length; i++) {
      if (i == 0) {
        currentStreak = 1;
      } else {
        final diff = sortedDates[i].difference(sortedDates[i - 1]).inDays;
        if (diff == 1) {
          currentStreak++;
        } else if (diff > 1) {
          currentStreak = 1;
        }
      }
      if (currentStreak > maxStreak) maxStreak = currentStreak;
    }
    return maxStreak;
  }
}
