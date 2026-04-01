import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/local/seed_data_service.dart';
import 'data/models/no_spend_challenge_model.dart';
import 'data/models/savings_goal_model.dart';
import 'data/models/transaction_model.dart';
import 'data/models/user_profile_model.dart';
import 'data/repositories/no_spend_challenge_repository.dart';
import 'data/repositories/savings_goal_repository.dart';
import 'data/repositories/transaction_repository.dart';
import 'data/repositories/user_profile_repository.dart';
import 'shared/providers/app_providers.dart';
import 'shared/providers/router_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters
  Hive.registerAdapter(TransactionModelAdapter());
  Hive.registerAdapter(SavingsGoalModelAdapter());
  Hive.registerAdapter(NoSpendChallengeModelAdapter());
  Hive.registerAdapter(UserProfileModelAdapter());

  // Open Hive boxes
  await Hive.openBox<TransactionModel>(AppConstants.transactionBox);
  await Hive.openBox<SavingsGoalModel>(AppConstants.savingsGoalBox);
  await Hive.openBox<NoSpendChallengeModel>(AppConstants.noSpendChallengeBox);
  await Hive.openBox<UserProfileModel>(AppConstants.userProfileBox);
  await Hive.openBox(AppConstants.settingsBox);

  // Seed data on first app launch (only if a profile exists = onboarding done)
  final settingsBox = Hive.box(AppConstants.settingsBox);
  final hasSeeded = settingsBox.get(AppConstants.keyHasSeededData, defaultValue: false) as bool;
  final profileRepo = UserProfileRepository();

  if (!hasSeeded && profileRepo.hasProfile) {
    final seedService = SeedDataService(
      TransactionRepository(),
      SavingsGoalRepository(),
    );
    await seedService.seedAll();
    await settingsBox.put(AppConstants.keyHasSeededData, true);
  }

  runApp(const ProviderScope(child: FiniaApp()));
}

class FiniaApp extends ConsumerWidget {
  const FiniaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final isDarkMode = ref.watch(isDarkModeProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: router,
    );
  }
}
