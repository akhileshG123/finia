import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';
import '../../data/models/transaction_model.dart';

class CurrencyFormatter {
  static String format(double amount, String currency) {
    final symbol = AppConstants.currencySymbols[currency] ?? currency;
    final formatter = NumberFormat('#,##0.00', 'en_US');
    return '$symbol${formatter.format(amount)}';
  }

  static String formatCompact(double amount, String currency) {
    final symbol = AppConstants.currencySymbols[currency] ?? currency;
    if (amount >= 1000000) {
      return '$symbol${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '$symbol${(amount / 1000).toStringAsFixed(1)}K';
    }
    return '$symbol${amount.toStringAsFixed(2)}';
  }
}

class DateFormatter {
  static String formatDate(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('MMM d').format(date);
  }

  static String formatDayName(DateTime date) {
    return DateFormat('EEE').format(date);
  }

  static String formatMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) return 'Today';
    if (dateOnly == yesterday) return 'Yesterday';
    return DateFormat('MMM d, yyyy').format(date);
  }
}

class CategoryUtils {
  static IconData getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant_rounded;
      case 'transport':
        return Icons.directions_car_rounded;
      case 'shopping':
        return Icons.shopping_bag_rounded;
      case 'health':
        return Icons.favorite_rounded;
      case 'entertainment':
        return Icons.movie_rounded;
      case 'bills':
        return Icons.receipt_long_rounded;
      case 'salary':
        return Icons.work_rounded;
      case 'savings':
        return Icons.savings_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  static Color getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return const Color(0xFFFF6B6B);
      case 'transport':
        return const Color(0xFF4ECDC4);
      case 'shopping':
        return const Color(0xFFFFB347);
      case 'health':
        return const Color(0xFF95E1D3);
      case 'entertainment':
        return const Color(0xFFA29BFE);
      case 'bills':
        return const Color(0xFFFD79A8);
      case 'salary':
        return const Color(0xFF00B894);
      case 'savings':
        return const Color(0xFF74B9FF);
      default:
        return const Color(0xFFB2BEC3);
    }
  }
}

/// Groups a list of transactions by date label
Map<String, List<TransactionModel>> groupTransactionsByDate(
    List<TransactionModel> transactions) {
  final Map<String, List<TransactionModel>> grouped = {};
  for (final tx in transactions) {
    final label = DateFormatter.formatRelative(tx.date);
    grouped.putIfAbsent(label, () => []).add(tx);
  }
  return grouped;
}
