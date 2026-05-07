/// # AI Analytics Service
///
/// Service for generating AI-powered financial insights using Google Generative AI.
/// Analyzes spending patterns, budget health, and provides personalized recommendations.
///
/// **Features:**
/// - Spending pattern analysis
/// - Budget health assessment
/// - Savings recommendations
/// - Goal progress insights
/// - Financial health scoring

import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/goal_model.dart';
import '../models/ai_insight_model.dart';

class AIAnalyticsService {
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  GenerativeModel? _model;

  GenerativeModel get _generativeModel {
    if (_apiKey.isEmpty) {
      throw StateError(
        'Missing GEMINI_API_KEY. Pass it with --dart-define=GEMINI_API_KEY=... or --dart-define-from-file=.env',
      );
    }

    return _model ??= GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: _apiKey,
    );
  }

  /// Generate AI insights from transaction history
  Future<List<AIInsight>> generateInsights({
    required List<TransactionModel> transactions,
    required List<BudgetModel> budgets,
    required List<GoalModel> goals,
  }) async {
    try {
      final insights = <AIInsight>[];

      // Analyze spending patterns
      final spendingInsights = await _analyzeSpendingPatterns(transactions);
      insights.addAll(spendingInsights);

      // Analyze budget health
      final budgetInsights = await _analyzeBudgetHealth(transactions, budgets);
      insights.addAll(budgetInsights);

      // Analyze savings potential
      final savingsInsights = await _analyzeSavingsPotential(transactions);
      insights.addAll(savingsInsights);

      // Analyze goal progress
      final goalInsights = await _analyzeGoalProgress(transactions, goals);
      insights.addAll(goalInsights);

      return insights;
    } catch (e) {
      print('Error generating AI insights: $e');
      return [];
    }
  }

  /// Analyze spending patterns
  Future<List<AIInsight>> _analyzeSpendingPatterns(
    List<TransactionModel> transactions,
  ) async {
    if (transactions.isEmpty) return [];

    final categorySpending = <String, double>{};
    final monthlyTotals = <String, double>{};

    for (var tx in transactions.where((t) => t.type == 'Expense')) {
      categorySpending[tx.category] = (categorySpending[tx.category] ?? 0) + tx.amount;
      final monthKey = '${tx.createdAt.year}-${tx.createdAt.month.toString().padLeft(2, '0')}';
      monthlyTotals[monthKey] = (monthlyTotals[monthKey] ?? 0) + tx.amount;
    }

    if (categorySpending.isEmpty) return [];

    final prompt = '''
    Analyze this spending pattern and provide one key insight:
    
    Category breakdown: ${categorySpending.entries.map((e) => '${e.key}: ₹${e.value.toStringAsFixed(2)}').join(', ')}
    
    Monthly totals: ${monthlyTotals.entries.map((e) => '${e.key}: ₹${e.value.toStringAsFixed(2)}').join(', ')}
    
    Provide ONE insightful observation about spending patterns. Format: "INSIGHT: [title] | RECOMMENDATION: [actionable step]"
    ''';

    try {
      final response = await _generativeModel.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';

      if (text.contains('INSIGHT:')) {
        final parts = text.split('|');
        final insight = parts[0].replaceAll('INSIGHT:', '').trim();
        final recommendation = parts.length > 1
            ? parts[1].replaceAll('RECOMMENDATION:', '').trim()
            : 'Review and optimize your spending.';

        return [
          AIInsight(
            id: 'spending_pattern_${DateTime.now().millisecondsSinceEpoch}',
            title: insight,
            description: 'Based on your recent spending patterns across categories.',
            category: 'spending_pattern',
            severity: 'info',
            recommendation: recommendation,
            confidence: 85,
            generatedAt: DateTime.now(),
            dataPoints: categorySpending,
          ),
        ];
      }
    } catch (e) {
      print('Error analyzing spending patterns: $e');
    }

    return [];
  }

  /// Analyze budget health
  Future<List<AIInsight>> _analyzeBudgetHealth(
    List<TransactionModel> transactions,
    List<BudgetModel> budgets,
  ) async {
    if (budgets.isEmpty) return [];

    final insights = <AIInsight>[];

    for (var budget in budgets) {
      final categoryExpense = transactions
          .where((t) => t.type == 'Expense' && t.category == budget.category)
          .fold<double>(0, (sum, t) => sum + t.amount);

      final percentageUsed = (categoryExpense / budget.limitAmount * 100).toStringAsFixed(1);
      final isOverBudget = categoryExpense > budget.limitAmount;

      final prompt = '''
      A user has a ${budget.category} budget of ₹${budget.limitAmount.toStringAsFixed(2)} and has spent ₹${categoryExpense.toStringAsFixed(2)} ($percentageUsed% used).
      ${isOverBudget ? 'They are over budget.' : 'They are within budget.'}
      
      Provide ONE actionable insight to help them manage this budget better.
      Format: "INSIGHT: [title] | SEVERITY: ${isOverBudget ? 'warning' : 'info'} | RECOMMENDATION: [action]"
      ''';

      try {
        final response = await _generativeModel.generateContent([Content.text(prompt)]);
        final text = response.text ?? '';

        if (text.contains('INSIGHT:')) {
          final parts = text.split('|');
          final insight = parts[0].replaceAll('INSIGHT:', '').trim();
          final severity =
              parts.length > 1 ? parts[1].replaceAll('SEVERITY:', '').trim() : 'info';
          final recommendation = parts.length > 2
              ? parts[2].replaceAll('RECOMMENDATION:', '').trim()
              : 'Review your spending.';

          insights.add(
            AIInsight(
              id: 'budget_${budget.category}_${DateTime.now().millisecondsSinceEpoch}',
              title: insight,
              description:
                  '${budget.category} - ₹${categoryExpense.toStringAsFixed(2)} of ₹${budget.limitAmount.toStringAsFixed(2)} ($percentageUsed%)',
              category: 'budget',
              severity: severity,
              recommendation: recommendation,
              confidence: 90,
              generatedAt: DateTime.now(),
              dataPoints: {
                'category': budget.category,
                'spent': categoryExpense,
                'limit': budget.limitAmount,
                'percentageUsed': double.parse(percentageUsed),
              },
            ),
          );
        }
      } catch (e) {
        print('Error analyzing budget health: $e');
      }
    }

    return insights;
  }

  /// Analyze savings potential
  Future<List<AIInsight>> _analyzeSavingsPotential(
    List<TransactionModel> transactions,
  ) async {
    final expenses = transactions.where((t) => t.type == 'Expense').toList();
    if (expenses.isEmpty) return [];

    final totalExpense = expenses.fold<double>(0, (sum, t) => sum + t.amount);
    final avgMonthlyExpense = totalExpense / (expenses.isNotEmpty ? 30 : 1);

    final prompt = '''
    A user spends approximately ₹${totalExpense.toStringAsFixed(2)} over the analyzed period.
    Average daily spending: ₹${avgMonthlyExpense.toStringAsFixed(2)}
    
    Provide ONE insight about their savings potential and suggest specific ways they could save.
    Format: "INSIGHT: [title] | RECOMMENDATION: [specific saving strategy]"
    ''';

    try {
      final response = await _generativeModel.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';

      if (text.contains('INSIGHT:')) {
        final parts = text.split('|');
        final insight = parts[0].replaceAll('INSIGHT:', '').trim();
        final recommendation = parts.length > 1
            ? parts[1].replaceAll('RECOMMENDATION:', '').trim()
            : 'Look for areas to cut unnecessary expenses.';

        return [
          AIInsight(
            id: 'savings_${DateTime.now().millisecondsSinceEpoch}',
            title: insight,
            description:
                'Based on your total spending of ₹${totalExpense.toStringAsFixed(2)}',
            category: 'savings',
            severity: 'info',
            recommendation: recommendation,
            confidence: 80,
            generatedAt: DateTime.now(),
            dataPoints: {
              'totalExpense': totalExpense,
              'avgDaily': avgMonthlyExpense,
            },
          ),
        ];
      }
    } catch (e) {
      print('Error analyzing savings potential: $e');
    }

    return [];
  }

  /// Analyze goal progress
  Future<List<AIInsight>> _analyzeGoalProgress(
    List<TransactionModel> transactions,
    List<GoalModel> goals,
  ) async {
    if (goals.isEmpty) return [];

    final insights = <AIInsight>[];

    for (var goal in goals) {
      final remainingAmount = goal.targetAmount - goal.currentAmount;
      final progress =
          ((goal.currentAmount / goal.targetAmount) * 100).toStringAsFixed(1);
      final daysRemaining = goal.deadline.difference(DateTime.now()).inDays;

      final prompt = '''
      A user has a goal to save ₹${goal.targetAmount.toStringAsFixed(2)} for "${goal.title}".
      They have saved ₹${goal.currentAmount.toStringAsFixed(2)} ($progress% complete).
      Days remaining until deadline: $daysRemaining
      
      Provide ONE motivational insight with a specific action to help them reach their goal.
      Format: "INSIGHT: [title] | RECOMMENDATION: [action]"
      ''';

      try {
        final response = await _generativeModel.generateContent([Content.text(prompt)]);
        final text = response.text ?? '';

        if (text.contains('INSIGHT:')) {
          final parts = text.split('|');
          final insight = parts[0].replaceAll('INSIGHT:', '').trim();
          final recommendation = parts.length > 1
              ? parts[1].replaceAll('RECOMMENDATION:', '').trim()
              : 'Keep working towards your goal!';

          insights.add(
            AIInsight(
              id: 'goal_${goal.id}_${DateTime.now().millisecondsSinceEpoch}',
              title: insight,
              description:
                  '${goal.title} - ${remainingAmount > 0 ? '₹${remainingAmount.toStringAsFixed(2)} remaining' : 'Goal achieved!'}',
              category: 'goal',
              severity: daysRemaining < 7 ? 'warning' : 'info',
              recommendation: recommendation,
              confidence: 85,
              generatedAt: DateTime.now(),
              dataPoints: {
                'goalTitle': goal.title,
                'targetAmount': goal.targetAmount,
                'currentAmount': goal.currentAmount,
                'progress': double.parse(progress),
                'daysRemaining': daysRemaining,
              },
            ),
          );
        }
      } catch (e) {
        print('Error analyzing goal progress: $e');
      }
    }

    return insights;
  }

  /// Get overall financial health score
  Future<int> calculateFinancialHealthScore({
    required List<TransactionModel> transactions,
    required List<BudgetModel> budgets,
    required List<GoalModel> goals,
  }) async {
    int score = 50; // Base score

    // Budget adherence
    int budgetsOnTrack = 0;
    for (var budget in budgets) {
      final spent = transactions
          .where((t) => t.type == 'Expense' && t.category == budget.category)
          .fold<double>(0, (sum, t) => sum + t.amount);
      if (spent <= budget.limitAmount) {
        budgetsOnTrack++;
      }
    }

    if (budgets.isNotEmpty) {
      score += (budgetsOnTrack ~/ budgets.length) * 15;
    }

    // Goal progress
    int goalsOnTrack = 0;
    for (var goal in goals) {
      final progress = goal.currentAmount / goal.targetAmount;
      final daysRemaining = goal.deadline.difference(DateTime.now()).inDays;
      final requiredDailyProgress = (1 - progress) / (daysRemaining > 0 ? daysRemaining : 1);

      if (progress >= 0.5 || requiredDailyProgress > 0) {
        goalsOnTrack++;
      }
    }

    if (goals.isNotEmpty) {
      score += (goalsOnTrack ~/ goals.length) * 20;
    }

    // Cap score at 100
    return score.clamp(0, 100);
  }
}
