import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/habit.dart';
import '../repositories/habit_repository.dart';

class HabitProvider with ChangeNotifier {
  final HabitRepository _repository = HabitRepository();
  List<Habit> _habits = [];

  List<Habit> get habits => _habits;

  HabitProvider() {
    _loadHabits();
  }

  Future<void> _loadHabits() async {
    _habits = await _repository.loadHabits();
    notifyListeners();
  }

  Future<void> addHabit(String title) async {
    final newHabit = Habit(
      id: const Uuid().v4(),
      title: title,
      completedDates: [],
      createdAt: DateTime.now(),
    );
    _habits.add(newHabit);
    await _repository.saveHabits(_habits);
    notifyListeners();
  }

  Future<void> deleteHabit(String id) async {
    _habits.removeWhere((habit) => habit.id == id);
    await _repository.saveHabits(_habits);
    notifyListeners();
  }

  Future<void> toggleCompletion(String id, DateTime date) async {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index != -1) {
      final habit = _habits[index];
      final isCompleted = habit.isCompletedOn(date);

      List<DateTime> newCompletedDates = List.from(habit.completedDates);
      if (isCompleted) {
        newCompletedDates.removeWhere(
          (d) =>
              d.year == date.year && d.month == date.month && d.day == date.day,
        );
      } else {
        newCompletedDates.add(date);
      }

      _habits[index] = Habit(
        id: habit.id,
        title: habit.title,
        completedDates: newCompletedDates,
        createdAt: habit.createdAt,
      );

      await _repository.saveHabits(_habits);
      notifyListeners();
    }
  }
}
