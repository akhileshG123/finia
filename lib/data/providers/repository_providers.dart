import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/transaction_repository.dart';
import '../repositories/user_profile_repository.dart';
import '../repositories/savings_goal_repository.dart';
import '../repositories/no_spend_challenge_repository.dart';

// Repository providers (singletons)
final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository();
});

final userProfileRepositoryProvider = Provider<UserProfileRepository>((ref) {
  return UserProfileRepository();
});

final savingsGoalRepositoryProvider = Provider<SavingsGoalRepository>((ref) {
  return SavingsGoalRepository();
});

final noSpendChallengeRepositoryProvider =
    Provider<NoSpendChallengeRepository>((ref) {
  return NoSpendChallengeRepository();
});
