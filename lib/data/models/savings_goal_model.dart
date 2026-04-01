import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'savings_goal_model.g.dart';

/// TypeId: 1
@HiveType(typeId: 1)
class SavingsGoalModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  double targetAmount;

  @HiveField(3)
  double currentAmount;

  @HiveField(4)
  DateTime deadline;

  SavingsGoalModel({
    String? id,
    required this.title,
    required this.targetAmount,
    required this.currentAmount,
    required this.deadline,
  }) : id = id ?? const Uuid().v4();

  double get progressPercentage =>
      targetAmount > 0 ? (currentAmount / targetAmount).clamp(0.0, 1.0) : 0.0;

  bool get isCompleted => currentAmount >= targetAmount;

  int get daysLeft {
    final now = DateTime.now();
    return deadline.difference(now).inDays;
  }
}
