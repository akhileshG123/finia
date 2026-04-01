import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_profile_model.dart';
import '../../core/constants/app_constants.dart';

class UserProfileRepository {
  Box<UserProfileModel> get _box =>
      Hive.box<UserProfileModel>(AppConstants.userProfileBox);

  static const String _profileKey = 'profile';

  UserProfileModel? getProfile() => _box.get(_profileKey);

  Future<void> saveProfile(UserProfileModel profile) async {
    await _box.put(_profileKey, profile);
  }

  Future<void> clearProfile() async {
    await _box.clear();
  }

  bool get hasProfile => _box.containsKey(_profileKey);

  ValueListenable<Box<UserProfileModel>> listenable() => _box.listenable();
}
