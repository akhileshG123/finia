import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/savings_goal_model.dart';
import '../../core/constants/app_constants.dart';

class SavingsGoalRepository {
  Box<SavingsGoalModel> get _box =>
      Hive.box<SavingsGoalModel>(AppConstants.savingsGoalBox);

  List<SavingsGoalModel> getAll() => _box.values.toList();

  Future<void> add(SavingsGoalModel goal) async {
    await _box.put(goal.id, goal);
  }

  Future<void> update(SavingsGoalModel goal) async {
    await _box.put(goal.id, goal);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> clearAll() async {
    await _box.clear();
  }

  ValueListenable<Box<SavingsGoalModel>> listenable() => _box.listenable();
}
