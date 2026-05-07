/// # AI Analytics Provider
///
/// State management for AI-generated insights.
/// Manages the lifecycle of AI insights, caching, and refresh logic.

import 'package:flutter/foundation.dart';
import '../models/ai_insight_model.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/goal_model.dart';
import '../services/ai_analytics_service.dart';

class AIAnalyticsProvider with ChangeNotifier {
  final AIAnalyticsService _aiService = AIAnalyticsService();

  List<AIInsight> _insights = [];
  int _healthScore = 0;
  bool _isLoading = false;
  String? _error;
  DateTime? _lastUpdated;

  // Getters
  List<AIInsight> get insights => _insights;
  int get healthScore => _healthScore;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime? get lastUpdated => _lastUpdated;

  /// Generate insights from current financial data
  Future<void> generateInsights({
    required List<TransactionModel> transactions,
    required List<BudgetModel> budgets,
    required List<GoalModel> goals,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Generate insights
      final newInsights = await _aiService.generateInsights(
        transactions: transactions,
        budgets: budgets,
        goals: goals,
      );

      // Calculate health score
      final score = await _aiService.calculateFinancialHealthScore(
        transactions: transactions,
        budgets: budgets,
        goals: goals,
      );

      _insights = newInsights;
      _healthScore = score;
      _lastUpdated = DateTime.now();
      _error = null;
    } catch (e) {
      _error = 'Failed to generate insights: $e';
      print(_error);
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Get insights by category
  List<AIInsight> getInsightsByCategory(String category) {
    return _insights.where((insight) => insight.category == category).toList();
  }

  /// Get insights by severity
  List<AIInsight> getInsightsBySeverity(String severity) {
    return _insights.where((insight) => insight.severity == severity).toList();
  }

  /// Get critical insights
  List<AIInsight> getCriticalInsights() {
    return _insights.where((insight) => insight.severity == 'critical').toList();
  }

  /// Get warning insights
  List<AIInsight> getWarningInsights() {
    return _insights.where((insight) => insight.severity == 'warning').toList();
  }

  /// Clear cached insights
  void clearInsights() {
    _insights = [];
    _healthScore = 0;
    _lastUpdated = null;
    notifyListeners();
  }

  /// Check if insights need refresh (older than 1 hour)
  bool needsRefresh() {
    if (_lastUpdated == null) return true;
    return DateTime.now().difference(_lastUpdated!).inHours >= 1;
  }

  @override
  void dispose() {
    super.dispose();
  }
}
