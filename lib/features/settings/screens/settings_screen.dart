import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/shared_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (profile == null) return const SizedBox();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          onPressed: () => context.go('/home'),
          icon: const Icon(Icons.arrow_back_ios_rounded),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Profile card
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      profile.name.isNotEmpty
                          ? profile.name[0].toUpperCase()
                          : 'U',
                      style: GoogleFonts.sora(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const Gap(16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.name, style: theme.textTheme.titleLarge),
                    Text(
                      'Finia User',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Gap(24),
          Text('Preferences', style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onBackground.withOpacity(0.5),
          )),
          const Gap(8),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.person_outline_rounded,
                  label: 'Name',
                  trailing: Text(profile.name, style: theme.textTheme.bodyMedium),
                  onTap: () => _EditNameDialog.show(context, ref, profile.name),
                ),
                const Divider(height: 1, indent: 56),
                _SettingsTile(
                  icon: Icons.attach_money_rounded,
                  label: 'Currency',
                  trailing: Text(profile.currency, style: theme.textTheme.bodyMedium),
                  onTap: () => _CurrencyPickerSheet.show(context, ref, profile.currency),
                ),
                const Divider(height: 1, indent: 56),
                _SettingsTile(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Monthly Budget',
                  trailing: Text(
                    '${AppConstants.currencySymbols[profile.currency] ?? profile.currency}${profile.monthlyBudget.toStringAsFixed(0)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  onTap: () => _EditBudgetDialog.show(context, ref, profile.monthlyBudget),
                ),
                const Divider(height: 1, indent: 56),
                _SettingsTile(
                  icon: isDark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  label: 'Dark Mode',
                  trailing: Switch.adaptive(
                    value: profile.isDarkMode,
                    activeColor: AppColors.primary,
                    onChanged: (val) async {
                      await ref
                          .read(userProfileProvider.notifier)
                          .updateProfile(isDarkMode: val);
                    },
                  ),
                ),
              ],
            ),
          ),
          const Gap(24),
          Text('Data', style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onBackground.withOpacity(0.5),
          )),
          const Gap(8),
          AppCard(
            padding: EdgeInsets.zero,
            child: _SettingsTile(
              icon: Icons.delete_outline_rounded,
              label: 'Clear All Data',
              labelColor: AppColors.expense,
              iconColor: AppColors.expense,
              onTap: () => _showClearDataDialog(context, ref),
            ),
          ),
          const Gap(24),
          Text('About', style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onBackground.withOpacity(0.5),
          )),
          const Gap(8),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.info_outline_rounded,
                  label: 'App Version',
                  trailing: Text(
                    AppConstants.appVersion,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                const Divider(height: 1, indent: 56),
                _SettingsTile(
                  icon: Icons.code_rounded,
                  label: 'Built with Flutter & Riverpod',
                  trailing: const Text('❤️'),
                ),
              ],
            ),
          ),
          const Gap(40),
          Center(
            child: Text(
              '${AppConstants.appName} v${AppConstants.appVersion}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onBackground.withOpacity(0.3),
              ),
            ),
          ),
          const Gap(40),
        ],
      ),
    );
  }

  Future<void> _showClearDataDialog(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text(
            'This will permanently delete all transactions, goals, and challenges. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Clear All',
              style: TextStyle(color: AppColors.expense),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(transactionsProvider.notifier).clearAll();
      await ref.read(savingsGoalsProvider.notifier).clearAll();
      await ref.read(noSpendChallengeProvider.notifier).clearAll();
    }
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? labelColor;
  final Color? iconColor;

  const _SettingsTile({
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
    this.labelColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Icon(icon,
          color: iconColor ?? theme.colorScheme.primary, size: 22),
      title: Text(
        label,
        style: theme.textTheme.bodyLarge?.copyWith(color: labelColor),
      ),
      trailing: trailing ?? (onTap != null
          ? Icon(Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurface.withOpacity(0.3))
          : null),
      onTap: onTap,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  final String current;
  final WidgetRef ref;

  const _EditNameDialog({required this.current, required this.ref});

  static Future<void> show(
      BuildContext context, WidgetRef ref, String current) {
    return showDialog(
      context: context,
      builder: (_) => ProviderScope(
        parent: ProviderScope.containerOf(context),
        child: _EditNameDialog(current: current, ref: ref),
      ),
    );
  }

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _c;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: widget.current);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Name'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _c,
          textCapitalization: TextCapitalization.words,
          decoration:
              const InputDecoration(labelText: 'Your Name'),
          validator: (v) =>
              v?.trim().isEmpty == true ? 'Enter a name' : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              await widget.ref
                  .read(userProfileProvider.notifier)
                  .updateProfile(name: _c.text.trim());
              if (context.mounted) Navigator.pop(context);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _EditBudgetDialog extends StatefulWidget {
  final double current;
  final WidgetRef ref;

  const _EditBudgetDialog({required this.current, required this.ref});

  static Future<void> show(
      BuildContext context, WidgetRef ref, double current) {
    return showDialog(
      context: context,
      builder: (_) => ProviderScope(
        parent: ProviderScope.containerOf(context),
        child: _EditBudgetDialog(current: current, ref: ref),
      ),
    );
  }

  @override
  State<_EditBudgetDialog> createState() => _EditBudgetDialogState();
}

class _EditBudgetDialogState extends State<_EditBudgetDialog> {
  late final TextEditingController _c;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: widget.current.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Monthly Budget'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
          ],
          decoration:
              const InputDecoration(labelText: 'Budget Amount'),
          validator: (v) {
            final n = double.tryParse(v ?? '');
            if (n == null || n <= 0) return 'Enter valid amount';
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              await widget.ref
                  .read(userProfileProvider.notifier)
                  .updateProfile(
                      monthlyBudget: double.parse(_c.text));
              if (context.mounted) Navigator.pop(context);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _CurrencyPickerSheet extends StatelessWidget {
  final String current;
  final WidgetRef ref;

  const _CurrencyPickerSheet({required this.current, required this.ref});

  static Future<void> show(
      BuildContext context, WidgetRef ref, String current) {
    return showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ProviderScope(
        parent: ProviderScope.containerOf(context),
        child: _CurrencyPickerSheet(current: current, ref: ref),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Select Currency', style: theme.textTheme.headlineSmall),
          const Gap(16),
          ...AppConstants.currencySymbols.entries.map((e) {
            final isSelected = e.key == current;
            return ListTile(
              leading: Text(e.value,
                  style: const TextStyle(fontSize: 20)),
              title: Text(e.key, style: theme.textTheme.bodyLarge),
              trailing: isSelected
                  ? Icon(Icons.check_circle_rounded,
                      color: theme.colorScheme.primary)
                  : null,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              tileColor: isSelected
                  ? theme.colorScheme.primary.withOpacity(0.08)
                  : null,
              onTap: () async {
                await ref
                    .read(userProfileProvider.notifier)
                    .updateProfile(currency: e.key);
                if (context.mounted) Navigator.pop(context);
              },
            );
          }),
          const Gap(20),
        ],
      ),
    );
  }
}
