import 'package:hive/hive.dart';

part 'user_profile_model.g.dart';

/// TypeId: 3
@HiveType(typeId: 3)
class UserProfileModel extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String currency;

  @HiveField(2)
  double monthlyBudget;

  @HiveField(3)
  bool isDarkMode;

  UserProfileModel({
    required this.name,
    this.currency = 'USD',
    this.monthlyBudget = 2000.0,
    this.isDarkMode = false,
  });
}
