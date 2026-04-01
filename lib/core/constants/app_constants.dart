// Application-wide constants
class AppConstants {
  // App info
  static const String appName = 'Finia';
  static const String appVersion = '1.0.0';

  // Hive box names
  static const String transactionBox = 'transactions';
  static const String savingsGoalBox = 'savings_goals';
  static const String noSpendChallengeBox = 'no_spend_challenges';
  static const String userProfileBox = 'user_profile';
  static const String settingsBox = 'settings';

  // Settings keys
  static const String keyHasOnboarded = 'has_onboarded';
  static const String keyIsDarkMode = 'is_dark_mode';
  static const String keyHasSeededData = 'has_seeded_data';

  // Transaction types
  static const String typeIncome = 'income';
  static const String typeExpense = 'expense';

  // Categories
  static const List<String> categories = [
    'Food',
    'Transport',
    'Shopping',
    'Health',
    'Entertainment',
    'Bills',
    'Salary',
    'Savings',
    'Other',
  ];

  // Currency symbols
  static const Map<String, String> currencySymbols = {
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'INR': '₹',
    'JPY': '¥',
    'CAD': 'CA\$',
    'AUD': 'A\$',
  };

  // No spend challenge durations
  static const List<int> challengeDurations = [7, 14, 30];

  // Streak milestones for badges
  static const List<int> streakMilestones = [3, 7, 14, 30];

  // Motivational messages by streak
  static String getMotivationalMessage(int streak) {
    if (streak == 0) return "Start your no-spend challenge today! 💪";
    if (streak < 3) return "Great start! Keep it going! 🌱";
    if (streak < 7) return "You're on fire! $streak days and counting! 🔥";
    if (streak < 14) return "One week! You're a financial warrior! ⚔️";
    if (streak < 30) return "Two weeks strong! Incredible discipline! 🏆";
    return "30 days! You're a legend! 👑";
  }
}
