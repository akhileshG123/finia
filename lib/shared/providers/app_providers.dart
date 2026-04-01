import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/user_profile_model.dart';
import '../../data/models/savings_goal_model.dart';
import '../../data/models/no_spend_challenge_model.dart';
import '../../data/repositories/no_spend_challenge_repository.dart';
import '../../data/providers/repository_providers.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../data/repositories/user_profile_repository.dart';
import '../../data/repositories/savings_goal_repository.dart';

/// Reactive list of all transactions (refreshed via invalidate)
final transactionsProvider = StateNotifierProvider<TransactionNotifier, List<TransactionModel>>((ref) {
  final repo = ref.watch(transactionRepositoryProvider);
  return TransactionNotifier(repo);
});

class TransactionNotifier extends StateNotifier<List<TransactionModel>> {
  final dynamic _repo;

  TransactionNotifier(this._repo) : super([]) {
    _load();
  }

  void _load() {
    state = _repo.getAll();
  }

  Future<void> add(TransactionModel tx) async {
    await _repo.add(tx);
    _load();
  }

  Future<void> update(TransactionModel tx) async {
    await _repo.update(tx);
    _load();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    _load();
  }

  Future<void> clearAll() async {
    await _repo.clearAll();
    _load();
  }

  void reload() => _load();
}

/// User profile state
final userProfileProvider = StateNotifierProvider<UserProfileNotifier, UserProfileModel?>((ref) {
  final repo = ref.watch(userProfileRepositoryProvider);
  return UserProfileNotifier(repo);
});

class UserProfileNotifier extends StateNotifier<UserProfileModel?> {
  final dynamic _repo;

  UserProfileNotifier(this._repo) : super(null) {
    state = _repo.getProfile();
  }

  Future<void> saveProfile(UserProfileModel profile) async {
    await _repo.saveProfile(profile);
    state = profile;
  }

  Future<void> updateProfile({
    String? name,
    String? currency,
    double? monthlyBudget,
    bool? isDarkMode,
  }) async {
    final current = state;
    if (current == null) return;

    final updated = UserProfileModel(
      name: name ?? current.name,
      currency: currency ?? current.currency,
      monthlyBudget: monthlyBudget ?? current.monthlyBudget,
      isDarkMode: isDarkMode ?? current.isDarkMode,
    );
    await _repo.saveProfile(updated);
    state = updated;
  }

  Future<void> clearProfile() async {
    await _repo.clearProfile();
    state = null;
  }
}

/// Dark mode state (derived from user profile)
final isDarkModeProvider = Provider<bool>((ref) {
  return ref.watch(userProfileProvider)?.isDarkMode ?? false;
});

final currencyProvider = Provider<String>((ref) {
  return ref.watch(userProfileProvider)?.currency ?? 'USD';
});

/// Savings goals state
final savingsGoalsProvider =
    StateNotifierProvider<SavingsGoalsNotifier, List<SavingsGoalModel>>((ref) {
  final repo = ref.watch(savingsGoalRepositoryProvider);
  return SavingsGoalsNotifier(repo);
});

class SavingsGoalsNotifier extends StateNotifier<List<SavingsGoalModel>> {
  final dynamic _repo;

  SavingsGoalsNotifier(this._repo) : super([]) {
    _load();
  }

  void _load() {
    state = _repo.getAll();
  }

  Future<void> add(SavingsGoalModel goal) async {
    await _repo.add(goal);
    _load();
  }

  Future<void> update(SavingsGoalModel goal) async {
    await _repo.update(goal);
    _load();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    _load();
  }

  Future<void> clearAll() async {
    await _repo.clearAll();
    _load();
  }
}

/// No-spend challenge state
final noSpendChallengeProvider =
    StateNotifierProvider<ChallengeNotifier, NoSpendChallengeModel?>((ref) {
  final repo = ref.watch(noSpendChallengeRepositoryProvider);
  return ChallengeNotifier(repo);
});

class ChallengeNotifier extends StateNotifier<NoSpendChallengeModel?> {
  final dynamic _repo;

  ChallengeNotifier(this._repo) : super(null) {
    state = _repo.getActiveChallenge();
  }

  Future<void> startChallenge(int durationDays) async {
    final challenge = NoSpendChallengeModel(
      startDate: DateTime.now(),
      durationDays: durationDays,
    );
    await _repo.saveChallenge(challenge);
    state = challenge;
  }

  Future<void> abandonChallenge() async {
    await _repo.deleteChallenge();
    state = null;
  }

  Future<void> markSpendDay(DateTime date) async {
    await _repo.markSpendDay(date);
    state = _repo.getActiveChallenge();
  }

  Future<void> clearAll() async {
    await _repo.clearAll();
    state = null;
  }
}

/// Onboarding state — whether user has completed onboarding
final hasOnboardedProvider = StateProvider<bool>((ref) {
  final profile = ref.watch(userProfileProvider);
  return profile != null;
});
