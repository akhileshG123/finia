import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/shared_widgets.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionsProvider);
    final currency = ref.watch(currencyProvider);
    final repo = ref.read(transactionRepositoryProvider);

    final now = DateTime.now();
    final thisMonth = repo.getThisMonth();
    final lastMonthStart = DateTime(now.year, now.month - 1, 1);
    final lastMonthEnd = DateTime(now.year, now.month, 0, 23, 59, 59);
    final lastMonthTxs = repo.getByDateRange(lastMonthStart, lastMonthEnd);

    final thisMonthExpenses = thisMonth
        .where((t) => t.isExpense)
        .fold(0.0, (s, t) => s + t.amount);
    final lastMonthExpenses = lastMonthTxs
        .where((t) => t.isExpense)
        .fold(0.0, (s, t) => s + t.amount);

    final expensesByCategory = <String, double>{};
    for (final t in thisMonth.where((t) => t.isExpense)) {
      expensesByCategory[t.category] =
          (expensesByCategory[t.category] ?? 0) + t.amount;
    }

    // Top category
    String? topCategory;
    double topAmount = 0;
    expensesByCategory.forEach((cat, amount) {
      if (amount > topAmount) {
        topAmount = amount;
        topCategory = cat;
      }
    });

    // Biggest transaction
    final allExpenses = transactions.where((t) => t.isExpense).toList();
    TransactionModel? biggest;
    if (allExpenses.isNotEmpty) {
      biggest = allExpenses.reduce((a, b) => a.amount > b.amount ? a : b);
    }

    // Average daily spending this month
    final daysElapsed = now.day;
    final avgDaily =
        daysElapsed > 0 ? thisMonthExpenses / daysElapsed : 0.0;

    // This week vs last week
    final weekStart =
        DateTime(now.year, now.month, now.day - now.weekday + 1);
    final lastWeekStart =
        weekStart.subtract(const Duration(days: 7));
    final lastWeekEnd =
        weekStart.subtract(const Duration(seconds: 1));

    final thisWeekTxs = repo.getByDateRange(weekStart, now);
    final lastWeekTxs = repo.getByDateRange(lastWeekStart, lastWeekEnd);

    final thisWeekExp = thisWeekTxs
        .where((t) => t.isExpense)
        .fold(0.0, (s, t) => s + t.amount);
    final lastWeekExp = lastWeekTxs
        .where((t) => t.isExpense)
        .fold(0.0, (s, t) => s + t.amount);

    if (transactions.isEmpty) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Text('Insights',
                    style: Theme.of(context).textTheme.headlineMedium),
              ),
              const Expanded(
                child: EmptyStateWidget(
                  icon: Icons.insights_outlined,
                  title: 'No data yet',
                  subtitle:
                      'Add some transactions to see your spending insights',
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Text('Insights',
                    style: Theme.of(context).textTheme.headlineMedium),
              ),
            ),
            const SliverGap(20),
            // Summary stats row
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Avg/Day',
                        value: CurrencyFormatter.format(avgDaily, currency),
                        icon: Icons.calendar_today_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: _StatCard(
                        label: 'This Week',
                        value: CurrencyFormatter.formatCompact(
                            thisWeekExp, currency),
                        icon: Icons.date_range_rounded,
                        color: AppColors.secondary,
                        subtitle: lastWeekExp > 0
                            ? thisWeekExp <= lastWeekExp
                                ? '↓ vs last week'
                                : '↑ vs last week'
                            : null,
                        subtitleColor: thisWeekExp <= lastWeekExp
                            ? AppColors.income
                            : AppColors.expense,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (topCategory != null) ...[
              const SliverGap(16),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _TopCategoryCard(
                    category: topCategory!,
                    amount: topAmount,
                    currency: currency,
                    totalExpenses: thisMonthExpenses,
                  ),
                ),
              ),
            ],
            const SliverGap(24),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SectionHeader(
                    title: 'Month-over-Month Spending'),
              ),
            ),
            const SliverGap(12),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _MonthComparisonChart(
                  lastMonth: lastMonthExpenses,
                  thisMonth: thisMonthExpenses,
                  currency: currency,
                ),
              ),
            ),
            const SliverGap(24),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SectionHeader(title: 'Category Breakdown'),
              ),
            ),
            const SliverGap(12),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) {
                  final sorted = expensesByCategory.entries.toList()
                    ..sort((a, b) => b.value.compareTo(a.value));
                  final entry = sorted[i];
                  final pct = thisMonthExpenses > 0
                      ? (entry.value / thisMonthExpenses * 100)
                          .toStringAsFixed(1)
                      : '0';
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: _CategoryBreakdownItem(
                      category: entry.key,
                      amount: entry.value,
                      percentage: double.parse(pct),
                      currency: currency,
                    ),
                  );
                },
                childCount: expensesByCategory.length,
              ),
            ),
            if (biggest != null) ...[
              const SliverGap(16),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SectionHeader(
                      title: 'Biggest Transaction This Month'),
                ),
              ),
              const SliverGap(8),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AppCard(
                    child: Row(
                      children: [
                        CategoryIcon(category: biggest!.category),
                        const Gap(12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                biggest.note ?? biggest.category,
                                style:
                                    Theme.of(context).textTheme.titleSmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${biggest.category} · ${DateFormatter.formatDate(biggest.date)}',
                                style:
                                    Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        AmountText(
                          amount: biggest.amount,
                          currency: currency,
                          isExpense: true,
                          style:
                              Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SliverGap(100),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;
  final Color? subtitleColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
    this.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const Gap(10),
          Text(value,
              style: GoogleFonts.sora(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface)),
          const Gap(2),
          Text(label, style: theme.textTheme.bodySmall),
          if (subtitle != null) ...[
            const Gap(2),
            Text(subtitle!,
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: subtitleColor)),
          ],
        ],
      ),
    );
  }
}

class _TopCategoryCard extends StatelessWidget {
  final String category;
  final double amount;
  final String currency;
  final double totalExpenses;

  const _TopCategoryCard({
    required this.category,
    required this.amount,
    required this.currency,
    required this.totalExpenses,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = CategoryUtils.getCategoryColor(category);
    final pct = totalExpenses > 0
        ? (amount / totalExpenses * 100).toStringAsFixed(1)
        : '0';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          CategoryIcon(category: category, size: 52),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Top spending category',
                  style: theme.textTheme.bodySmall?.copyWith(color: color),
                ),
                Text(category, style: theme.textTheme.titleLarge),
                Text(
                  '${CurrencyFormatter.format(amount, currency)} ($pct% of total)',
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

class _MonthComparisonChart extends StatelessWidget {
  final double lastMonth;
  final double thisMonth;
  final String currency;

  const _MonthComparisonChart({
    required this.lastMonth,
    required this.thisMonth,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final maxY = (lastMonth > thisMonth ? lastMonth : thisMonth) * 1.3;

    return AppCard(
      child: SizedBox(
        height: 180,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceEvenly,
            maxY: maxY > 0 ? maxY : 100,
            barGroups: [
              BarChartGroupData(
                x: 0,
                barRods: [
                  BarChartRodData(
                    toY: lastMonth,
                    color: isDark
                        ? AppColors.surfaceVariantDark.withOpacity(2)
                        : const Color(0xFFCBD5E1),
                    width: 50,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(8)),
                  ),
                ],
              ),
              BarChartGroupData(
                x: 1,
                barRods: [
                  BarChartRodData(
                    toY: thisMonth,
                    gradient: const LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [AppColors.primary, AppColors.primaryLight],
                    ),
                    width: 50,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(8)),
                  ),
                ],
              ),
            ],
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
                    final labels = ['Last Month', 'This Month'];
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        labels[value.toInt()],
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

class _CategoryBreakdownItem extends StatelessWidget {
  final String category;
  final double amount;
  final double percentage;
  final String currency;

  const _CategoryBreakdownItem({
    required this.category,
    required this.amount,
    required this.percentage,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = CategoryUtils.getCategoryColor(category);

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          CategoryIcon(category: category, size: 40, iconSize: 20),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(category, style: theme.textTheme.titleSmall),
                    Text(
                      CurrencyFormatter.format(amount, currency),
                      style: theme.textTheme.titleSmall
                          ?.copyWith(color: AppColors.expense),
                    ),
                  ],
                ),
                const Gap(6),
                Row(
                  children: [
                    Expanded(
                      child: GradientProgressBar(
                        progress: percentage / 100,
                        startColor: color,
                        endColor:
                            color.withOpacity(0.5),
                        height: 5,
                      ),
                    ),
                    const Gap(8),
                    Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
