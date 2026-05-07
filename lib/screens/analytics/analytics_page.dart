/// # Analytics Page
/// 
/// Comprehensive financial analytics and budget management.
/// Displays spending patterns, budget status, and monthly reports.
/// 
/// **Main Sections:**
/// 1. **Budget Alerts Panel**
///    - Shows critical budgets (over or at risk)
///    - Color-coded severity
///    - Quick action to resolve
/// 
/// 2. **Budget Progress**
///    - Category-wise budget tracking
///    - Progress bars showing spending vs limit
///    - Over-budget highlighting
///    - Remaining amount calculation
/// 
/// 3. **Expense Breakdown**
///    - Pie chart by category
///    - Total expense amount
///    - Category-wise percentages
/// 
/// 4. **Income vs Expense**
///    - Bar chart comparing monthly income and expense
///    - Month navigation
///    - Trend analysis
/// 
/// **Features:**
/// - Set budget limits (toolbar button)
/// - Share monthly report as CSV (toolbar button)
/// - Pull-to-refresh all data
/// - Offline mode indicator
/// - Loading states
/// 
/// **Reports:**
/// - Monthly CSV export includes:
///   - Summary (Income, Expense, Balance)
///   - Budget status
///   - Transaction list
///   - Goals snapshot
/// 
/// **User Actions:**
/// - View spending trends
/// - Identify over-budget categories
/// - Set budget limits from this screen
/// - Export reports for external analysis
/// - Refresh data manually

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/goal_provider.dart';
import '../../services/monthly_report_service.dart';
import '../../widgets/budget_alerts_panel.dart';
import '../../widgets/offline_state_banner.dart';
import 'ai_insights_screen.dart';

/// Displays financial analytics and budget management.
class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  int touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    // Schedule the data fetch after the first build frame.
    // This is important because fetch methods trigger notifyListeners(), 
    // which cannot be called during the build phase of a widget.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
      final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);
      final goalProvider = Provider.of<GoalProvider>(context, listen: false);
      
      // Concurrently fetch all necessary data for the analytics screen.
      // This includes the full transaction history, current budgets, and financial goals.
      await Future.wait([
        transactionProvider.fetchTransactions(),
        budgetProvider.fetchBudgets(),
        goalProvider.fetchGoals(),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Analytics"),
        actions: [
          // Navigates to the AI Insights screen for automated spending analysis.
          IconButton(
            tooltip: 'AI Insights',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AIInsightsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.auto_awesome),
          ),
          // Opens a dialog to set a new monthly budget limit for a category.
          IconButton(
            tooltip: 'Set budget',
            onPressed: () => _showSetBudgetDialog(context),
            icon: const Icon(Icons.account_balance_wallet_outlined),
          ),
          // Generates and shares a text-based monthly financial report.
          IconButton(
            tooltip: 'Share monthly report',
            onPressed: () => _shareMonthlyReport(context),
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      // Consumer3 allows us to listen to and rebuild based on changes in three different providers simultaneously.
      body: Consumer3<TransactionProvider, BudgetProvider, GoalProvider>(
        builder: (context, transactionProvider, budgetProvider, goalProvider, child) {
          // Display a loading indicator if data is being fetched and the list is currently empty.
          if (transactionProvider.isLoading && transactionProvider.transactions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // Group transactions by category to calculate total expense per category for the charts.
          final totalExpense = transactionProvider.totalExpense;
          final Map<String, double> categoryMap = {};
          for (var tx in transactionProvider.transactions) {
            if (tx.type == 'Expense') {
              categoryMap[tx.category] = (categoryMap[tx.category] ?? 0) + tx.amount;
            }
          }
          // Sort categories by amount spent descending.
          final sortedCategories = categoryMap.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          return RefreshIndicator(
            onRefresh: () async {
              // Manual pull-to-refresh logic.
              await Future.wait([
                Provider.of<TransactionProvider>(context, listen: false).fetchTransactions(),
                Provider.of<BudgetProvider>(context, listen: false).fetchBudgets(),
                Provider.of<GoalProvider>(context, listen: false).fetchGoals(),
              ]);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Banner shown when the device is detected to be offline.
                  if (transactionProvider.isOffline || budgetProvider.isOffline || goalProvider.isOffline) ...[
                    const OfflineStateBanner(),
                    const SizedBox(height: 24),
                  ],
                  // Panel highlighting critical budget situations (near or over limit).
                  BudgetAlertsPanel(budgets: budgetProvider.budgets),
                  const SizedBox(height: 32),
                  // List of all active budgets with progress bars.
                  if (budgetProvider.budgets.isNotEmpty) ...[
                    Text(
                      "Budget Progress",
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    ...budgetProvider.budgets.map((budget) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.cardTheme.color,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: budget.isOverBudget
                                ? theme.colorScheme.error.withValues(alpha: 0.5)
                                : theme.colorScheme.outlineVariant,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(budget.category, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Row(
                                  children: [
                                    // Highlight text in red if the budget limit has been exceeded.
                                    Text(
                                      "₹${budget.currentSpending.toStringAsFixed(0)} / ₹${budget.limitAmount.toStringAsFixed(0)}",
                                      style: TextStyle(
                                        color: budget.isOverBudget ? theme.colorScheme.error : theme.colorScheme.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    // Button to remove a budget tracking for a category.
                                    IconButton(
                                      onPressed: () async {
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: const Text('Delete Budget'),
                                            content: Text('Remove ${budget.category} budget? You can recreate it anytime.'),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(context, false),
                                                child: const Text('Cancel'),
                                              ),
                                              ElevatedButton(
                                                onPressed: () => Navigator.pop(context, true),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: theme.colorScheme.error,
                                                ),
                                                child: const Text('Delete'),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirm == true) {
                                          try {
                                            await Provider.of<BudgetProvider>(context, listen: false).deleteBudget(budget.id);
                                            if (!mounted) return;
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('${budget.category} budget deleted')),
                                            );
                                          } catch (e) {
                                            if (!mounted) return;
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text('Failed to delete budget')),
                                            );
                                          }
                                        }
                                      },
                                      icon: Icon(Icons.delete_outline_rounded, size: 20, color: theme.colorScheme.error),
                                      tooltip: 'Delete budget',
                                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                      padding: const EdgeInsets.all(4),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Animated progress bar for smooth visual feedback on spending ratio.
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: budget.progress.clamp(0.0, 1.0)),
                              duration: const Duration(milliseconds: 900),
                              curve: Curves.easeOutCubic,
                              builder: (context, animatedProgress, child) {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: animatedProgress,
                                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                    color: budget.isOverBudget ? theme.colorScheme.error : theme.colorScheme.primary,
                                    minHeight: 8,
                                  ),
                                );
                              },
                            ),
                            if (budget.isOverBudget)
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  "Exceeded by ₹${(budget.currentSpending - budget.limitAmount).toStringAsFixed(0)}",
                                  style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
                                ),
                              ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 32),
                  ],
                  Text(
                    "Expense Allocation",
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  // Pie Chart showing percentage-wise distribution of expenses across categories.
                  if (totalExpense > 0)
                    AspectRatio(
                      aspectRatio: 1.3,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (context, animationProgress, child) {
                          return PieChart(
                            swapAnimationDuration: const Duration(milliseconds: 650),
                            swapAnimationCurve: Curves.easeOutCubic,
                            PieChartData(
                              pieTouchData: PieTouchData(
                                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                                  setState(() {
                                    if (!event.isInterestedForInteractions ||
                                        pieTouchResponse == null ||
                                        pieTouchResponse.touchedSection == null) {
                                      touchedIndex = -1;
                                      return;
                                    }
                                    touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                                  });
                                },
                              ),
                              borderData: FlBorderData(show: false),
                              sectionsSpace: 4,
                              centerSpaceRadius: 60,
                              sections: _showingSections(sortedCategories, theme, animationProgress),
                            ),
                          );
                        },
                      ),
                    )
                  else
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: theme.cardTheme.color,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: theme.colorScheme.outlineVariant, width: 1.5),
                      ),
                      child: const Center(child: Text("No expense data for chart")),
                    ),
                  const SizedBox(height: 32),
                  Text(
                    "Spending Details",
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  // Detailed list view of expenses per category with secondary progress indicators.
                  if (sortedCategories.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Center(child: Text("No expenses recorded.")),
                    )
                  else
                    ...sortedCategories.map((entry) {
                      final percent = totalExpense == 0 ? 0.0 : entry.value / totalExpense;
                      final barColor = _getCategoryColor(sortedCategories.indexOf(entry), theme);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.cardTheme.color,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: theme.colorScheme.outlineVariant, width: 1.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text(
                                  "₹${entry.value.toStringAsFixed(0)}",
                                  style: TextStyle(
                                    color: barColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: percent.clamp(0.0, 1.0)),
                              duration: const Duration(milliseconds: 900),
                              curve: Curves.easeOutCubic,
                              builder: (context, animatedProgress, child) {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: animatedProgress,
                                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                    color: barColor,
                                    minHeight: 6,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Generates the individual sections for the PieChart.
  /// Handles animations and interactive "touched" state.
  List<PieChartSectionData> _showingSections(
    List<MapEntry<String, double>> entries,
    ThemeData theme,
    double animationProgress,
  ) {
    final total = entries.fold(0.0, (sum, item) => sum + item.value);
    
    // Only show top 6 categories in the chart to prevent clutter; others are grouped/omitted for clarity.
    return List.generate(entries.length > 6 ? 6 : entries.length, (i) {
      final isTouched = i == touchedIndex;
      final fontSize = isTouched ? 20.0 : 12.0;
      final radius = isTouched ? 70.0 : 60.0;
      final entry = entries[i];
      final percentage = (entry.value / total * 100);

      return PieChartSectionData(
        color: _getCategoryColor(i, theme),
        value: entry.value * animationProgress,
        title: isTouched ? '₹${entry.value.toStringAsFixed(0)}' : '${percentage.toStringAsFixed(0)}%',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: const [Shadow(color: Colors.black26, blurRadius: 2)],
        ),
      );
    });
  }

  /// Helper to pick a distinct color for each category slice in charts.
  Color _getCategoryColor(int index, ThemeData theme) {
    final List<Color> colors = [
      theme.colorScheme.primary,
      theme.colorScheme.secondary,
      theme.colorScheme.tertiary,
      Colors.orangeAccent,
      Colors.tealAccent,
      Colors.purpleAccent,
    ];
    return colors[index % colors.length];
  }

  /// Builds a comprehensive report text from the current state and opens the platform share sheet.
  Future<void> _shareMonthlyReport(BuildContext context) async {
    final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
    final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);
    final goalProvider = Provider.of<GoalProvider>(context, listen: false);
    final reportMonth = DateTime.now();
    
    // Delegate report generation to a dedicated service.
    final reportText = MonthlyReportService.buildReport(
      month: reportMonth,
      transactions: transactionProvider.transactions,
      budgets: budgetProvider.budgets,
      goals: goalProvider.goals,
    );

    await Share.share(
      reportText,
      subject: 'SpendSnap Monthly Report - ${DateFormat('MMMM yyyy').format(reportMonth)}',
    );
  }

  /// Shows a modal dialog to create or update a category budget.
  Future<void> _showSetBudgetDialog(BuildContext context) async {
    final categoryController = TextEditingController();
    final limitController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Set Budget'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(
                labelText: 'Category',
                hintText: 'Food, Travel, Shopping',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: limitController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Monthly limit',
                prefixText: '₹ ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final category = categoryController.text.trim();
              final limit = double.tryParse(limitController.text.trim());

              // Validation for user input.
              if (category.isEmpty || limit == null || limit <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Enter a valid category and amount')),
                );
                return;
              }

              // Update the budget through the provider.
              await Provider.of<BudgetProvider>(context, listen: false).setBudget(category, limit);
              if (!context.mounted) return;
              Navigator.pop(dialogContext);
              
              // Refresh budget data to reflect the new budget immediately.
              await Provider.of<BudgetProvider>(context, listen: false).fetchBudgets();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Budget set for $category')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
