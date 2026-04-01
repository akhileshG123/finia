import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/transaction_model.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/shared_widgets.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() =>
      _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'All';
  String? _selectedCategory;

  final _filterOptions = ['All', 'Income', 'Expense'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TransactionModel> _filterTransactions(List<TransactionModel> all) {
    return all.where((tx) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        if (!tx.category.toLowerCase().contains(q) &&
            !(tx.note?.toLowerCase().contains(q) ?? false)) {
          return false;
        }
      }
      // Type filter
      if (_selectedFilter == 'Income' && tx.isExpense) return false;
      if (_selectedFilter == 'Expense' && tx.isIncome) return false;
      // Category filter
      if (_selectedCategory != null && tx.category != _selectedCategory) {
        return false;
      }
      return true;
    }).toList();
  }

  Map<String, List<TransactionModel>> _groupByDate(
      List<TransactionModel> txs) {
    final grouped = <String, List<TransactionModel>>{};
    for (final tx in txs) {
      final label = DateFormatter.formatRelative(tx.date);
      grouped.putIfAbsent(label, () => []).add(tx);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(transactionsProvider);
    final currency = ref.watch(currencyProvider);
    final filtered = _filterTransactions(transactions);
    final grouped = _groupByDate(filtered);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // App bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Transactions',
                      style: Theme.of(context).textTheme.headlineMedium),
                ],
              ),
            ),
            const Gap(16),
            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Search transactions...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
              ),
            ),
            const Gap(12),
            // Filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  ..._filterOptions.map((f) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChipWidget(
                          label: f,
                          isSelected: _selectedFilter == f &&
                              _selectedCategory == null,
                          onSelected: () => setState(() {
                            _selectedFilter = f;
                            _selectedCategory = null;
                          }),
                          selectedColor: f == 'Income'
                              ? AppColors.income
                              : f == 'Expense'
                                  ? AppColors.expense
                                  : AppColors.primary,
                        ),
                      )),
                  ...AppConstants.categories.map((c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChipWidget(
                          label: c,
                          isSelected: _selectedCategory == c,
                          onSelected: () => setState(() {
                            _selectedCategory =
                                _selectedCategory == c ? null : c;
                            if (_selectedCategory != null) {
                              _selectedFilter = 'All';
                            }
                          }),
                          selectedColor: CategoryUtils.getCategoryColor(c),
                        ),
                      )),
                ],
              ),
            ),
            const Gap(12),
            Expanded(
              child: filtered.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.receipt_long_outlined,
                      title: 'No transactions found',
                      subtitle: _searchQuery.isNotEmpty
                          ? 'Try a different search term'
                          : 'Add your first transaction using the + button',
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      children: grouped.entries.map((entry) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                entry.key,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onBackground
                                          .withOpacity(0.5),
                                    ),
                              ),
                            ),
                            ...entry.value.map((tx) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _SwipeableTransactionCard(
                                    transaction: tx,
                                    currency: currency,
                                    onDelete: () => _deleteTransaction(tx),
                                    onTap: () => AddTransactionSheet.show(
                                        context, ref,
                                        existing: tx),
                                  ),
                                )),
                          ],
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => AddTransactionSheet.show(context, ref),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Future<void> _deleteTransaction(TransactionModel tx) async {
    await ref.read(transactionsProvider.notifier).delete(tx.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Transaction deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              await ref.read(transactionsProvider.notifier).add(tx);
            },
          ),
        ),
      );
    }
  }
}

class _SwipeableTransactionCard extends StatelessWidget {
  final TransactionModel transaction;
  final String currency;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const _SwipeableTransactionCard({
    required this.transaction,
    required this.currency,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey(transaction.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: AppColors.expense,
            foregroundColor: Colors.white,
            icon: Icons.delete_rounded,
            borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(16)),
          ),
        ],
      ),
      child: TransactionCard(
        transaction: transaction,
        currency: currency,
        onTap: onTap,
      ),
    );
  }
}

/// Reusable transaction card widget
class TransactionCard extends StatelessWidget {
  final TransactionModel transaction;
  final String currency;
  final VoidCallback? onTap;

  const TransactionCard({
    super.key,
    required this.transaction,
    required this.currency,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          CategoryIcon(category: transaction.category),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.note?.isNotEmpty == true
                      ? transaction.note!
                      : transaction.category,
                  style: theme.textTheme.titleSmall,
                  overflow: TextOverflow.ellipsis,
                ),
                const Gap(2),
                Text(
                  '${transaction.category} · ${DateFormatter.formatShortDate(transaction.date)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Gap(8),
          AmountText(
            amount: transaction.amount,
            currency: currency,
            isExpense: transaction.isExpense,
          ),
        ],
      ),
    );
  }
}

/// Add / Edit Transaction Bottom Sheet
class AddTransactionSheet extends ConsumerStatefulWidget {
  final TransactionModel? existing;

  const AddTransactionSheet({super.key, this.existing});

  static Future<void> show(BuildContext context, WidgetRef ref,
      {TransactionModel? existing}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProviderScope(
        parent: ProviderScope.containerOf(context),
        child: AddTransactionSheet(existing: existing),
      ),
    );
  }

  @override
  ConsumerState<AddTransactionSheet> createState() =>
      _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String _type = 'expense';
  String _category = 'Food';
  DateTime _date = DateTime.now();

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final tx = widget.existing!;
      _amountController.text = tx.amount.toStringAsFixed(2);
      _noteController.text = tx.note ?? '';
      _type = tx.type;
      _category = tx.category;
      _date = tx.date;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text.replaceAll(',', ''));
    final tx = TransactionModel(
      id: widget.existing?.id,
      amount: amount,
      type: _type,
      category: _category,
      date: _date,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );

    if (_isEditing) {
      await ref.read(transactionsProvider.notifier).update(tx);
    } else {
      await ref.read(transactionsProvider.notifier).add(tx);
      // Mark spend day on challenge if expense
      if (tx.isExpense) {
        await ref
            .read(noSpendChallengeProvider.notifier)
            .markSpendDay(tx.date);
      }
    }

    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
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
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withOpacity(0.15),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isEditing ? 'Edit Transaction' : 'Add Transaction',
                  style: theme.textTheme.headlineSmall,
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded,
                      color:
                          theme.colorScheme.onSurface.withOpacity(0.5)),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Type toggle
                    Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.surfaceVariantDark
                            : AppColors.surfaceVariantLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _TypeToggle(
                            label: 'Expense',
                            icon: Icons.arrow_upward_rounded,
                            isSelected: _type == 'expense',
                            color: AppColors.expense,
                            onTap: () => setState(() => _type = 'expense'),
                          ),
                          _TypeToggle(
                            label: 'Income',
                            icon: Icons.arrow_downward_rounded,
                            isSelected: _type == 'income',
                            color: AppColors.income,
                            onTap: () => setState(() => _type = 'income'),
                          ),
                        ],
                      ),
                    ),
                    const Gap(16),
                    // Amount
                    TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                        prefixIcon: Icon(Icons.attach_money_rounded),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Enter an amount';
                        }
                        final n = double.tryParse(v);
                        if (n == null || n <= 0) {
                          return 'Enter a valid amount';
                        }
                        return null;
                      },
                    ),
                    const Gap(16),
                    // Category grid
                    Text('Category',
                        style: theme.textTheme.titleSmall),
                    const Gap(8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppConstants.categories.map((cat) {
                        final isSelected = _category == cat;
                        final color = CategoryUtils.getCategoryColor(cat);
                        return GestureDetector(
                          onTap: () => setState(() => _category = cat),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color.withOpacity(0.2)
                                  : (isDark
                                      ? AppColors.surfaceVariantDark
                                      : AppColors.surfaceVariantLight),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? color
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                    CategoryUtils.getCategoryIcon(cat),
                                    size: 16,
                                    color:
                                        isSelected ? color : theme.colorScheme.onSurface.withOpacity(0.5)),
                                const Gap(6),
                                Text(
                                  cat,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: isSelected
                                        ? color
                                        : theme.colorScheme.onSurface.withOpacity(0.6),
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const Gap(16),
                    // Date picker
                    GestureDetector(
                      onTap: _pickDate,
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
                              DateFormatter.formatDate(_date),
                              style: theme.textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Gap(16),
                    // Note field
                    TextFormField(
                      controller: _noteController,
                      maxLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Note (optional)',
                        prefixIcon: Icon(Icons.note_outlined),
                      ),
                    ),
                    const Gap(24),
                    // Save button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _save,
                        child: Text(_isEditing ? 'Update' : 'Save Transaction'),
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

class _TypeToggle extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _TypeToggle({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 18,
                  color: isSelected ? Colors.white : color.withOpacity(0.5)),
              const Gap(6),
              Text(
                label,
                style: GoogleFonts.dmSans(
                  color: isSelected ? Colors.white : color.withOpacity(0.7),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
