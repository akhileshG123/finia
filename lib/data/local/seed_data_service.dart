import '../../data/models/transaction_model.dart';
import '../../data/models/savings_goal_model.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../data/repositories/savings_goal_repository.dart';

/// Seeds the app with realistic mock data on first launch.
class SeedDataService {
  final TransactionRepository _txRepo;
  final SavingsGoalRepository _goalRepo;

  SeedDataService(this._txRepo, this._goalRepo);

  Future<void> seedAll() async {
    await _seedTransactions();
    await _seedGoals();
  }

  Future<void> _seedTransactions() async {
    final now = DateTime.now();
    final transactions = [
      // This month
      TransactionModel(
        amount: 3200.00,
        type: 'income',
        category: 'Salary',
        date: DateTime(now.year, now.month, 1),
        note: 'Monthly salary - April',
      ),
      TransactionModel(
        amount: 85.50,
        type: 'expense',
        category: 'Food',
        date: DateTime(now.year, now.month, 2),
        note: 'Grocery shopping at Whole Foods',
      ),
      TransactionModel(
        amount: 45.00,
        type: 'expense',
        category: 'Transport',
        date: DateTime(now.year, now.month, 3),
        note: 'Monthly transit pass',
      ),
      TransactionModel(
        amount: 120.00,
        type: 'expense',
        category: 'Shopping',
        date: DateTime(now.year, now.month, 5),
        note: 'New sneakers',
      ),
      TransactionModel(
        amount: 500.00,
        type: 'income',
        category: 'Other',
        date: DateTime(now.year, now.month, 6),
        note: 'Freelance design work',
      ),
      TransactionModel(
        amount: 35.99,
        type: 'expense',
        category: 'Entertainment',
        date: DateTime(now.year, now.month, 7),
        note: 'Netflix + Spotify subscriptions',
      ),
      TransactionModel(
        amount: 200.00,
        type: 'expense',
        category: 'Bills',
        date: DateTime(now.year, now.month, 8),
        note: 'Electricity + Internet bill',
      ),
      TransactionModel(
        amount: 60.00,
        type: 'expense',
        category: 'Health',
        date: DateTime(now.year, now.month, 10),
        note: 'Gym membership',
      ),
      TransactionModel(
        amount: 42.75,
        type: 'expense',
        category: 'Food',
        date: DateTime(now.year, now.month, 12),
        note: 'Dinner with friends',
      ),
      TransactionModel(
        amount: 250.00,
        type: 'expense',
        category: 'Shopping',
        date: DateTime(now.year, now.month, 14),
        note: 'New laptop bag',
      ),
      TransactionModel(
        amount: 15.00,
        type: 'expense',
        category: 'Food',
        date: DateTime(now.year, now.month, 15),
        note: 'Coffee & lunch',
      ),
      TransactionModel(
        amount: 88.00,
        type: 'expense',
        category: 'Health',
        date: DateTime(now.year, now.month, 16),
        note: 'Pharmacy & supplements',
      ),
      // Last month
      TransactionModel(
        amount: 3200.00,
        type: 'income',
        category: 'Salary',
        date: DateTime(now.year, now.month - 1, 1),
        note: 'Monthly salary - March',
      ),
      TransactionModel(
        amount: 380.00,
        type: 'expense',
        category: 'Bills',
        date: DateTime(now.year, now.month - 1, 5),
        note: 'Rent contribution',
      ),
      TransactionModel(
        amount: 110.00,
        type: 'expense',
        category: 'Food',
        date: DateTime(now.year, now.month - 1, 10),
        note: 'Weekly groceries',
      ),
      TransactionModel(
        amount: 75.00,
        type: 'expense',
        category: 'Entertainment',
        date: DateTime(now.year, now.month - 1, 18),
        note: 'Concert tickets',
      ),
      TransactionModel(
        amount: 200.00,
        type: 'income',
        category: 'Savings',
        date: DateTime(now.year, now.month - 1, 25),
        note: 'Savings withdrawal for goal',
      ),
    ];

    for (final tx in transactions) {
      await _txRepo.add(tx);
    }
  }

  Future<void> _seedGoals() async {
    final now = DateTime.now();
    final goals = [
      SavingsGoalModel(
        title: 'Emergency Fund',
        targetAmount: 5000.00,
        currentAmount: 1800.00,
        deadline: DateTime(now.year, now.month + 6, 1),
      ),
      SavingsGoalModel(
        title: 'Vacation to Japan 🇯🇵',
        targetAmount: 3000.00,
        currentAmount: 750.00,
        deadline: DateTime(now.year, now.month + 9, 1),
      ),
    ];

    for (final goal in goals) {
      await _goalRepo.add(goal);
    }
  }
}
