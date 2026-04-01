import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/no_spend_challenge_model.dart';
import '../../core/constants/app_constants.dart';

class NoSpendChallengeRepository {
  Box<NoSpendChallengeModel> get _box =>
      Hive.box<NoSpendChallengeModel>(AppConstants.noSpendChallengeBox);

  static const String _challengeKey = 'active_challenge';

  NoSpendChallengeModel? getActiveChallenge() => _box.get(_challengeKey);

  Future<void> saveChallenge(NoSpendChallengeModel challenge) async {
    await _box.put(_challengeKey, challenge);
  }

  Future<void> deleteChallenge() async {
    await _box.delete(_challengeKey);
  }

  Future<void> clearAll() async {
    await _box.clear();
  }

  /// Mark a day as a spend day in the active challenge.
  /// Returns true if challenge was updated.
  Future<bool> markSpendDay(DateTime date) async {
    final challenge = getActiveChallenge();
    if (challenge == null || !challenge.isActive) return false;

    final dateOnly = DateTime(date.year, date.month, date.day);
    if (!challenge.isDayInChallenge(dateOnly)) return false;
    if (challenge.hasSpentOnDay(dateOnly)) return false;

    challenge.spendDays.add(dateOnly);
    await _box.put(_challengeKey, challenge);
    return true;
  }

  ValueListenable<Box<NoSpendChallengeModel>> listenable() =>
      _box.listenable();
}
