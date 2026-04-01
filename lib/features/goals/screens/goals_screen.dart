import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/savings_goal_model.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/shared_widgets.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challenge = ref.watch(noSpendChallengeProvider);
    final goals = ref.watch(savingsGoalsProvider);
    final currency = ref.watch(currencyProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Text('Goals & Challenges',
                    style: Theme.of(context).textTheme.headlineMedium),
              ),
            ),
            const SliverGap(24),
            // No Spend Challenge
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _NoChallengeSection(challenge: challenge),
              ),
            ),
            const SliverGap(24),
            // Savings Goals
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SectionHeader(
                  title: 'Savings Goals',
                  action: 'Add Goal',
                  onAction: () => _AddGoalSheet.show(context, ref),
                ),
              ),
            ),
            const SliverGap(12),
            if (goals.isEmpty)
              SliverToBoxAdapter(
                child: EmptyStateWidget(
                  icon: Icons.savings_outlined,
                  title: 'No savings goals yet',
                  subtitle:
                      'Set a savings goal to track your progress toward your dreams',
                  action: ElevatedButton.icon(
                    onPressed: () => _AddGoalSheet.show(context, ref),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Goal'),
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => Padding(
                    padding:
                        const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: _SavingsGoalCard(
                        goal: goals[i], currency: currency),
                  ),
                  childCount: goals.length,
                ),
              ),
            const SliverGap(100),
          ],
        ),
      ),
    );
  }
}

class _NoChallengeSection extends ConsumerWidget {
  final dynamic challenge;

  const _NoChallengeSection({this.challenge});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    if (challenge == null || !challenge.isActive) {
      return _StartChallengeCard(ref: ref);
    }

    // Active challenge
    final streak = challenge.currentStreak;
    final message = AppConstants.getMotivationalMessage(streak);
    final milestones = AppConstants.streakMilestones;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Streak card
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF6B35), Color(0xFFFF8E53)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF6B35).withOpacity(0.35),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No Spend Challenge',
                        style: GoogleFonts.dmSans(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Gap(4),
                      Row(
                        children: [
                          const Text('🔥', style: TextStyle(fontSize: 28)),
                          const Gap(8),
                          Text(
                            '$streak',
                            style: GoogleFonts.sora(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Gap(6),
                          Text(
                            'day streak',
                            style: GoogleFonts.dmSans(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('End Challenge?'),
                          content: const Text(
                              'Are you sure you want to end this challenge?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () async {
                                await ref
                                    .read(noSpendChallengeProvider.notifier)
                                    .abandonChallenge();
                                if (context.mounted) Navigator.pop(context);
                              },
                              child: const Text('End',
                                  style:
                                      TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(
                      'End',
                      style: GoogleFonts.dmSans(
                          color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const Gap(12),
              Text(
                message,
                style: GoogleFonts.dmSans(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 13,
                ),
              ),
              const Gap(16),
              // Progress bar
              GradientProgressBar(
                progress: streak / challenge.durationDays,
                startColor: Colors.white.withOpacity(0.5),
                endColor: Colors.white,
                height: 6,
              ),
              const Gap(6),
              Text(
                '$streak / ${challenge.durationDays} days',
                style: GoogleFonts.dmSans(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const Gap(16),
        // Badges
        Text('Achievements', style: theme.textTheme.titleSmall),
        const Gap(8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: milestones.map((m) {
            final achieved = streak >= m;
            return _BadgeItem(
              days: m,
              achieved: achieved,
            );
          }).toList(),
        ),
        const Gap(16),
        // Mini calendar
        Text('Challenge Calendar',
            style: theme.textTheme.titleSmall),
        const Gap(8),
        AppCard(
          padding: const EdgeInsets.all(12),
          child: _ChallengeCalendar(challenge: challenge),
        ),
      ],
    );
  }
}

class _ChallengeCalendar extends StatelessWidget {
  final dynamic challenge;

  const _ChallengeCalendar({required this.challenge});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final start = challenge.startDate;
    final days = challenge.durationDays;

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: List.generate(days, (i) {
        final day = DateTime(start.year, start.month, start.day + i);
        final dayOnly = DateTime(day.year, day.month, day.day);
        final isToday = dayOnly.isAtSameMomentAs(
            DateTime(now.year, now.month, now.day));
        final isFuture = dayOnly.isAfter(DateTime(now.year, now.month, now.day));
        final hasSpent = challenge.hasSpentOnDay(day);

        Color bgColor;
        if (isFuture) {
          bgColor = const Color(0xFFE2E8F0);
        } else if (hasSpent) {
          bgColor = AppColors.expense.withOpacity(0.8);
        } else {
          bgColor = AppColors.income.withOpacity(0.8);
        }

        return Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(6),
            border: isToday
                ? Border.all(color: AppColors.primary, width: 2)
                : null,
          ),
          child: Center(
            child: Text(
              '${i + 1}',
              style: GoogleFonts.dmSans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isFuture
                    ? const Color(0xFF94A3B8)
                    : Colors.white,
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _BadgeItem extends StatelessWidget {
  final int days;
  final bool achieved;

  const _BadgeItem({required this.days, required this.achieved});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final emoji = days == 3
        ? '🌱'
        : days == 7
            ? '🔥'
            : days == 14
                ? '⚔️'
                : '👑';

    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: achieved
                ? const Color(0xFFFF6B35).withOpacity(0.15)
                : theme.colorScheme.onSurface.withOpacity(0.05),
            shape: BoxShape.circle,
            border: Border.all(
              color: achieved
                  ? const Color(0xFFFF6B35)
                  : theme.colorScheme.onSurface.withOpacity(0.15),
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              achieved ? emoji : '🔒',
              style: TextStyle(
                  fontSize: 24,
                  color: achieved ? null : Colors.grey.shade400),
            ),
          ),
        ),
        const Gap(4),
        Text(
          '$days days',
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: achieved
                ? const Color(0xFFFF6B35)
                : theme.colorScheme.onSurface.withOpacity(0.4),
          ),
        ),
      ],
    );
  }
}

class _StartChallengeCard extends StatelessWidget {
  final WidgetRef ref;

  const _StartChallengeCard({required this.ref});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                    child: Text('🔥', style: TextStyle(fontSize: 24))),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('No Spend Challenge',
                        style: theme.textTheme.titleMedium),
                    Text(
                      'Can you go without spending?',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Gap(16),
          Text('Choose your challenge duration:',
              style: theme.textTheme.bodyMedium),
          const Gap(12),
          Row(
            children: AppConstants.challengeDurations.map((d) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ElevatedButton(
                    onPressed: () async {
                      await ref
                          .read(noSpendChallengeProvider.notifier)
                          .startChallenge(d);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xFFFF6B35).withOpacity(0.1),
                      foregroundColor: const Color(0xFFFF6B35),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text('$d days',
                        style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w700)),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _SavingsGoalCard extends StatelessWidget {
  final SavingsGoalModel goal;
  final String currency;

  const _SavingsGoalCard({required this.goal, required this.currency});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = (goal.progressPercentage * 100).toStringAsFixed(1);
    final daysLeft = goal.daysLeft;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                    Text(goal.title, style: theme.textTheme.titleMedium),
                    Text(
                      daysLeft > 0
                          ? '$daysLeft days remaining'
                          : goal.isCompleted
                              ? 'Goal reached! 🎉'
                              : 'Deadline passed',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: daysLeft > 0
                            ? theme.colorScheme.onSurface.withOpacity(0.5)
                            : goal.isCompleted
                                ? AppColors.income
                                : AppColors.expense,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$pct%',
                style: GoogleFonts.sora(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const Gap(12),
          GradientProgressBar(
            progress: goal.progressPercentage,
            startColor: AppColors.primary,
            endColor: AppColors.secondary,
            height: 8,
          ),
          const Gap(8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                CurrencyFormatter.format(goal.currentAmount, currency),
                style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.primary, fontWeight: FontWeight.w600),
              ),
              Text(
                'of ${CurrencyFormatter.format(goal.targetAmount, currency)}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddGoalSheet extends ConsumerStatefulWidget {
  const _AddGoalSheet();

  static Future<void> show(BuildContext context, WidgetRef ref) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProviderScope(
        parent: ProviderScope.containerOf(context),
        child: const _AddGoalSheet(),
      ),
    );
  }

  @override
  ConsumerState<_AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends ConsumerState<_AddGoalSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _targetController = TextEditingController();
  final _currentController = TextEditingController(text: '0');
  DateTime _deadline = DateTime.now().add(const Duration(days: 90));

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    _currentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final goal = SavingsGoalModel(
      title: _titleController.text.trim(),
      targetAmount: double.parse(_targetController.text),
      currentAmount: double.tryParse(_currentController.text) ?? 0.0,
      deadline: _deadline,
    );

    await ref.read(savingsGoalsProvider.notifier).add(goal);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withOpacity(0.15),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('New Savings Goal',
                    style: theme.textTheme.headlineSmall),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded,
                      color: theme.colorScheme.onSurface.withOpacity(0.5)),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Goal Title',
                        prefixIcon: Icon(Icons.flag_rounded),
                      ),
                      validator: (v) =>
                          v?.trim().isEmpty == true ? 'Enter a title' : null,
                    ),
                    const Gap(12),
                    TextFormField(
                      controller: _targetController,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Target Amount',
                        prefixIcon: Icon(Icons.attach_money_rounded),
                      ),
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        if (n == null || n <= 0) return 'Enter valid amount';
                        return null;
                      },
                    ),
                    const Gap(12),
                    TextFormField(
                      controller: _currentController,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Amount Already Saved',
                        prefixIcon: Icon(Icons.savings_rounded),
                      ),
                    ),
                    const Gap(12),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _deadline,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now()
                              .add(const Duration(days: 365 * 5)),
                        );
                        if (picked != null) {
                          setState(() => _deadline = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.surfaceVariantDark
                              : AppColors.surfaceVariantLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: isDark
                                  ? AppColors.dividerDark
                                  : AppColors.dividerLight),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today_rounded,
                                size: 20,
                                color: theme.colorScheme.primary),
                            const Gap(10),
                            Text(
                              'Deadline: ${DateFormatter.formatDate(_deadline)}',
                              style: theme.textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Gap(24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _save,
                        child: const Text('Create Goal'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
