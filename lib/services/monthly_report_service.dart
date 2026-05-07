/// # Monthly Report Service
/// 
/// Generates CSV-formatted monthly financial reports.
/// Exports transaction history, budget status, and goals snapshot.
/// 
/// **Report Contents:**
/// 1. **Summary Section**
///    - Total Income
///    - Total Expenses
///    - Net Balance
///    - Transaction count
///    - Budget and goal counts
/// 
/// 2. **Budget Watch Section**
///    - Category budget limits
///    - Amount spent vs limit
///    - Remaining budget
///    - Status (Healthy/At risk/Over budget)
/// 
/// 3. **Transactions Section**
///    - Date, Type (Income/Expense), Category
///    - Amount, Note for each transaction
///    - Sorted by date (newest first)
/// 
/// 4. **Goals Snapshot Section**
///    - Goal titles with emojis
///    - Target vs saved amounts
///    - Progress percentage
///    - Deadline date
///    - Completion status
/// 
/// **Usage:**
/// - Generate report from Analytics page
/// - Share via email/messaging as CSV
/// - Import into Excel for further analysis
/// - Track financial progress over time
/// 
/// **CSV Format:**
/// Properly escaped CSV with quoted fields containing commas or newlines

import 'package:intl/intl.dart';

import '../models/budget_model.dart';
import '../models/goal_model.dart';
import '../models/transaction_model.dart';

/// Generates monthly financial reports in CSV format.
class MonthlyReportService {
  static String buildReport({
    required DateTime month,
    required List<TransactionModel> transactions,
    required List<BudgetModel> budgets,
    required List<GoalModel> goals,
  }) {
    final monthKey = DateFormat('yyyy-MM').format(month);
    final monthLabel = DateFormat('MMMM yyyy').format(month);
    final generatedAt = DateFormat('MMM dd, yyyy • hh:mm a').format(DateTime.now());

    final monthTransactions = transactions.where((tx) {
      return DateFormat('yyyy-MM').format(tx.createdAt) == monthKey;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final monthBudgets = budgets.where((budget) => budget.month == monthKey).toList()
      ..sort((a, b) => b.progress.compareTo(a.progress));

    final income = monthTransactions
        .where((transaction) => transaction.type == 'Income')
        .fold<double>(0, (total, transaction) => total + transaction.amount);
    final expense = monthTransactions
        .where((transaction) => transaction.type == 'Expense')
        .fold<double>(0, (total, transaction) => total + transaction.amount);
    final balance = income - expense;

    final report = StringBuffer()
      ..writeln('SpendSnap Monthly Report')
      ..writeln('Month: $monthLabel')
      ..writeln('Generated: $generatedAt')
      ..writeln()
      ..writeln('Summary')
      ..writeln('Income,₹${income.toStringAsFixed(2)}')
      ..writeln('Expense,₹${expense.toStringAsFixed(2)}')
      ..writeln('Balance,₹${balance.toStringAsFixed(2)}')
      ..writeln('Transactions,${monthTransactions.length}')
      ..writeln('Budgets,${monthBudgets.length}')
      ..writeln('Goals,${goals.length}')
      ..writeln()
      ..writeln('Budget Watch')
      ..writeln('Category,Limit,Spent,Remaining,Status')
      ..writeln(monthBudgets.isEmpty
          ? 'No budgets set,,,,No budgets tracked'
          : monthBudgets
              .map((budget) => [
                    budget.category,
                    '₹${budget.limitAmount.toStringAsFixed(2)}',
                    '₹${budget.currentSpending.toStringAsFixed(2)}',
                    '₹${budget.remaining.toStringAsFixed(2)}',
                    budget.isOverBudget ? 'Over budget' : budget.progress >= 0.8 ? 'At risk' : 'Healthy',
                  ].join(','))
              .join('\n'))
      ..writeln()
      ..writeln('Transactions')
      ..writeln('Date,Type,Category,Amount,Note')
      ..writeln(monthTransactions.isEmpty
          ? 'No transactions,,,,Recorded for this month'
          : monthTransactions
              .map((transaction) => [
                    DateFormat('MMM dd, yyyy').format(transaction.createdAt),
                    transaction.type,
                    transaction.category,
                    '₹${transaction.amount.toStringAsFixed(2)}',
                    _escapeCsv(transaction.note),
                  ].join(','))
              .join('\n'))
      ..writeln()
      ..writeln('Goals Snapshot')
      ..writeln('Title,Category,Target,Saved,Progress,Deadline,Status')
      ..writeln(goals.isEmpty
          ? 'No goals set,,,,,,Set your first goal to track progress'
          : goals
              .map((goal) => [
                    _escapeCsv(goal.title),
                    goal.category,
                    '₹${goal.targetAmount.toStringAsFixed(2)}',
                    '₹${goal.currentAmount.toStringAsFixed(2)}',
                    '${(goal.progress * 100).toStringAsFixed(0)}%',
                    DateFormat('MMM dd, yyyy').format(goal.deadline),
                    goal.isCompleted ? 'Completed' : 'In progress',
                  ].join(','))
              .join('\n'));

    return report.toString();
  }

  static String _escapeCsv(String value) {
    final safe = value.replaceAll('"', '""');
    if (safe.contains(',') || safe.contains('\n') || safe.contains('"')) {
      return '"$safe"';
    }
    return safe;
  }
}