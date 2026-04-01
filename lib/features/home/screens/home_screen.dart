import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../transactions/screens/transactions_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final transactions = ref.watch(transactionsProvider);
    final goals = ref.watch(savingsGoalsProvider);
    final currency = ref.watch(currencyProvider);

    if (profile == null) return const SizedBox();

    final repo = ref.read(transactionRepositoryProvider);
    final totalIncome = repo.getTotalIncome();
    final totalExpenses = repo.getTotalExpenses();
    final balance = repo.getBalance();
    final recentTx = transactions.take(5).toList();
    final expensesByCategory = repo.getExpensesByCategory();
    final dailyExpenses = repo.getDailyExpenses(7);
    final monthlyExpenses = repo.getThisMonth()
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
    final budget = profile.monthlyBudget;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(transactionsProvider);
          },
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: _buildHeader(context, profile.name),
                ),
              ),
              const SliverGap(16),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _BalanceSummaryCard(
                    balance: balance,
                    totalIncome: totalIncome,
                    totalExpenses: totalExpenses,
                    currency: currency,
                  ),
                ),
              ),
              if (expensesByCategory.isNotEmpty) ...[
                const SliverGap(24),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SectionHeader(title: 'Spending by Category'),
                  ),
                ),
                const SliverGap(16),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 220,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _SpendingDonutChart(
                        expensesByCategory: expensesByCategory,
                        currency: currency,
                      ),
                    ),
                  ),
                ),
              ],
              const SliverGap(24),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SectionHeader(title: 'Last 7 Days'),
                ),
              ),
              const SliverGap(16),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _WeeklyBarChart(
                    dailyExpenses: dailyExpenses,
                    currency: currency,
                  ),
                ),
              ),
              if (goals.isNotEmpty) ...[
                const SliverGap(24),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SectionHeader(title: 'Savings Progress'),
                  ),
                ),
                const SliverGap(12),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _BudgetProgress(
                      spent: monthlyExpenses,
                      budget: budget,
                      currency: currency,
                    ),
                  ),
                ),
                const SliverGap(12),
                ...goals.take(2).map((goal) => SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: _GoalProgressCard(goal: goal, currency: currency),
                  ),
                )),
              ] else ...[
                const SliverGap(24),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _BudgetProgress(
                      spent: monthlyExpenses,
                      budget: budget,
                      currency: currency,
                    ),
                  ),
                ),
              ],
              const SliverGap(24),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SectionHeader(
                    title: 'Recent Transactions',
                    action: recentTx.isNotEmpty ? 'See All' : null,
                    onAction: () => context.go('/transactions'),
                  ),
                ),
              ),
              const SliverGap(12),
              if (recentTx.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyStateWidget(
                    icon: Icons.receipt_long_outlined,
                    title: 'No transactions yet',
                    subtitle: 'Tap the + button to add your first transaction',
                    action: ElevatedButton.icon(
                      onPressed: () => context.go('/transactions'),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Transaction'),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: TransactionCard(
                        transaction: recentTx[i],
                        currency: currency,
                        onTap: () => context.go('/transactions'),
                      ),
                    ),
                    childCount: recentTx.length,
                  ),
                ),
              const SliverGap(100),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddTransactionSheet.show(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add'),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String name) {
    final now = DateTime.now();
    final hour = now.hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good morning';
    } else if (hour < 17) {
      greeting = 'Good afternoon';
    } else {
      greeting = 'Good evening';
    }
    final dateStr = DateFormat('EEEE, MMMM d').format(now);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$greeting, $name 👋',
              style: GoogleFonts.sora(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const Gap(2),
            Text(
              dateStr,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5),
                  ),
            ),
          ],
        ),
        GestureDetector(
          onTap: () => context.push('/settings'),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : 'U',
                style: GoogleFonts.sora(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BalanceSummaryCard extends StatelessWidget {
  final double balance;
  final double totalIncome;
  final double totalExpenses;
  final String currency;

  const _BalanceSummaryCard({
    required this.balance,
    required this.totalIncome,
    required this.totalExpenses,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Balance',
            style: GoogleFonts.dmSans(
              color: Colors.white.withOpacity(0.8),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Gap(8),
          Text(
            CurrencyFormatter.format(balance, currency),
            style: GoogleFonts.sora(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const Gap(24),
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: 'Income',
                  amount: totalIncome,
                  currency: currency,
                  icon: Icons.arrow_downward_rounded,
                  color: const Color(0xFF4AE3B5),
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white.withOpacity(0.2),
              ),
              Expanded(
                child: _StatItem(
                  label: 'Expenses',
                  amount: totalExpenses,
                  currency: currency,
                  icon: Icons.arrow_upward_rounded,
                  color: const Color(0xFFFF8A80),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final double amount;
  final String currency;
  final IconData icon;
  final Color color;

  const _StatItem({
    required this.label,
    required this.amount,
    required this.currency,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const Gap(8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.dmSans(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
              Text(
                CurrencyFormatter.formatCompact(amount, currency),
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpendingDonutChart extends StatelessWidget {
  final Map<String, double> expensesByCategory;
  final String currency;

  const _SpendingDonutChart({
    required this.expensesByCategory,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final total = expensesByCategory.values.fold(0.0, (a, b) => a + b);
    final entries = expensesByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final sections = entries.map((e) {
      final color = CategoryUtils.getCategoryColor(e.key);
      return PieChartSectionData(
        value: e.value,
        color: color,
        radius: 55,
        showTitle: false,
      );
    }).toList();

    return Row(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: 50,
              sectionsSpace: 3,
              pieTouchData: PieTouchData(enabled: false),
            ),
          ),
        ),
        const Gap(16),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: entries.take(5).map((e) {
              final color = CategoryUtils.getCategoryColor(e.key);
              final pct = (e.value / total * 100).toStringAsFixed(1);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                          color: color, shape: BoxShape.circle),
                    ),
                    const Gap(8),
                    Expanded(
                      child: Text(
                        e.key,
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '$pct%',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _WeeklyBarChart extends StatelessWidget {
  final Map<DateTime, double> dailyExpenses;
  final String currency;

  const _WeeklyBarChart({required this.dailyExpenses, required this.currency});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final entries = dailyExpenses.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final maxValue = entries.map((e) => e.value).fold(0.0, (a, b) => a > b ? a : b);

    return AppCard(
      child: SizedBox(
        height: 160,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: maxValue > 0 ? maxValue * 1.3 : 100,
            barGroups: entries.asMap().entries.map((entry) {
              final i = entry.key;
              final e = entry.value;
              return BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: e.value,
                    gradient: const LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [AppColors.primary, AppColors.primaryLight],
                    ),
                    width: 28,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6)),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: maxValue > 0 ? maxValue * 1.3 : 100,
                      color: isDark
                          ? AppColors.surfaceVariantDark
                          : AppColors.surfaceVariantLight,
                    ),
                  ),
                ],
              );
            }).toList(),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (i < 0 || i >= entries.length) return const SizedBox();
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        DateFormatter.formatDayName(entries[i].key),
                        style: theme.textTheme.labelSmall,
                      ),
                    );
                  },
                  reservedSize: 28,
                ),
              ),
            ),
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
          ),
          swapAnimationDuration: const Duration(milliseconds: 800),
          swapAnimationCurve: Curves.easeInOut,
        ),
      ),
    );
  }
}

class _BudgetProgress extends StatelessWidget {
  final double spent;
  final double budget;
  final String currency;

  const _BudgetProgress({
    required this.spent,
    required this.budget,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;
    final remaining = (budget - spent).clamp(0.0, double.infinity);
    final isOverBudget = spent > budget;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Monthly Budget', style: theme.textTheme.titleSmall),
              Text(
                isOverBudget ? 'Over budget!' : 'On track 👍',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isOverBudget ? AppColors.expense : AppColors.income,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Gap(12),
          GradientProgressBar(
            progress: progress,
            startColor: isOverBudget ? AppColors.expense : AppColors.primary,
            endColor: isOverBudget
                ? const Color(0xFFFF8A80)
                : AppColors.primaryLight,
            height: 10,
          ),
          const Gap(8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${CurrencyFormatter.format(spent, currency)} spent',
                style: theme.textTheme.bodySmall,
              ),
              Text(
                isOverBudget
                    ? 'Exceeded by ${CurrencyFormatter.format(spent - budget, currency)}'
                    : '${CurrencyFormatter.format(remaining, currency)} left',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isOverBudget ? AppColors.expense : theme.colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoalProgressCard extends StatelessWidget {
  final dynamic goal;
  final String currency;

  const _GoalProgressCard({required this.goal, required this.currency});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = (goal.progressPercentage * 100).toStringAsFixed(0);

    return AppCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.savings_rounded,
                color: AppColors.primary, size: 22),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(goal.title,
                        style: theme.textTheme.titleSmall,
                        overflow: TextOverflow.ellipsis),
                    Text('$pct%',
                        style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
                const Gap(6),
                GradientProgressBar(
                  progress: goal.progressPercentage,
                  startColor: AppColors.primary,
                  endColor: AppColors.secondary,
                  height: 6,
                ),
                const Gap(4),
                Text(
                  '${CurrencyFormatter.format(goal.currentAmount, currency)} / ${CurrencyFormatter.format(goal.targetAmount, currency)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
