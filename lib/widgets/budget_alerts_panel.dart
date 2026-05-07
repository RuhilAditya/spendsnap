/// # Budget Alerts Panel Widget
/// 
/// Shows critical budget alerts and warnings.
/// Displays categories that are over budget or at risk.
/// 
/// **Three States:**
/// 1. **No Budgets:** Shows prompt to create budgets
/// 2. **All Healthy:** Shows "All on track" message
/// 3. **With Alerts:** Shows critical and at-risk items
/// 
/// **Alert Levels:**
/// - **Critical (Red):** Over budget (spending > limit)
/// - **At Risk (Orange):** 80%+ of budget spent
/// 
/// **Information per Alert:**
/// - Category name
/// - Amount spent vs limit
/// - Progress bar with color coding
/// - How much exceeded (if over budget)
/// 
/// **Usage:**
/// - Top of Analytics page
/// - Quick visual alert system
/// - Encourages budget management
/// - Shows top 3 alerts at a time
/// 
/// **Design:**
/// - Color-coded by severity
/// - Proper spacing and typography
/// - Respects theme colors

import 'package:flutter/material.dart';

import '../models/budget_model.dart';

/// Displays alerts for budgets that are over or at risk.
class BudgetAlertsPanel extends StatelessWidget {
  const BudgetAlertsPanel({super.key, required this.budgets});

  final List<BudgetModel> budgets;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Identify budgets that have consumed at least 80% of their allocated limit
    final alerts = budgets.where((budget) => budget.progress >= 0.8).toList()
      ..sort((a, b) => b.progress.compareTo(a.progress)); // Sort by progress to show worst first
    
    // Distinguish between critical (over 100%) and at-risk (80-100%)
    final criticalCount = alerts.where((budget) => budget.isOverBudget).length;
    final warningCount = alerts.length - criticalCount;

    // Edge case: No budgets configured
    if (budgets.isEmpty) {
      return _PanelShell(
        theme: theme,
        title: 'Budget Watch',
        subtitle: 'Set monthly budgets to unlock alerts and spending signals.',
        accent: theme.colorScheme.primary,
        child: Text(
          'No budgets tracked yet. Create one from the analytics screen to start monitoring spending.',
          style: theme.textTheme.bodyMedium,
        ),
      );
    }

    // Edge case: All budgets are within safe spending limits
    if (alerts.isEmpty) {
      return _PanelShell(
        theme: theme,
        title: 'Budget Watch',
        subtitle: 'All budgets are on track this month.',
        accent: Colors.green,
        child: Text(
          'Nothing is close to the limit right now. Keep using the app and this panel will surface categories before they tip over.',
          style: theme.textTheme.bodyMedium,
        ),
      );
    }

    // Main alert view showing specific problematic categories
    return _PanelShell(
      theme: theme,
      title: 'Budget Watch',
      subtitle: '$criticalCount critical, $warningCount at risk',
      // Color code the panel accent based on severity
      accent: criticalCount > 0 ? theme.colorScheme.error : Colors.orange,
      child: Column(
        children: alerts.take(3).map((budget) { // Limit to top 3 to keep the UI clean
          final isCritical = budget.isOverBudget;
          final label = isCritical ? 'Over budget' : 'At risk';
          final color = isCritical ? theme.colorScheme.error : Colors.orange;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withValues(alpha: 0.25), width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        budget.category,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _SeverityChip(label: label, color: color),
                  ],
                ),
                const SizedBox(height: 10),
                // Animate progress bar fill
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: budget.progress.clamp(0.0, 1.0)),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedProgress, child) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: animatedProgress,
                        minHeight: 8,
                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                        color: color,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  '₹${budget.currentSpending.toStringAsFixed(0)} spent of ₹${budget.limitAmount.toStringAsFixed(0)}',
                  style: theme.textTheme.bodyMedium,
                ),
                // Explicitly show the over-expenditure amount for critical alerts
                if (isCritical)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Exceeded by ₹${(budget.currentSpending - budget.limitAmount).toStringAsFixed(0)}',
                      style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _PanelShell extends StatelessWidget {
  const _PanelShell({
    required this.theme,
    required this.title,
    required this.subtitle,
    required this.child,
    required this.accent,
  });

  final ThemeData theme;
  final String title;
  final String subtitle;
  final Widget child;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: accent.withValues(alpha: 0.25), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.warning_amber_rounded, color: accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _SeverityChip extends StatelessWidget {
  const _SeverityChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 11),
      ),
    );
  }
}