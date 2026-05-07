/// # Budget Model
/// 
/// Represents a monthly budget limit for a spending category.
/// Helps users control spending by setting limits per category per month.
/// 
/// **Fields:**
/// - id: Unique identifier
/// - category: Spending category (Food, Shopping, Entertainment, etc.)
/// - limitAmount: Maximum amount to spend this month
/// - currentSpending: Amount already spent
/// - month: Format YYYY-MM (e.g., "2024-01")
/// 
/// **Computed Properties:**
/// - progress: Percentage of budget spent (0.0 to 1.0)
/// - isOverBudget: Whether spending exceeded limit
/// - remaining: Amount still available to spend
/// 
/// **Usage:**
/// - Shows budget progress in Analytics page
/// - Triggers alerts when approaching or exceeding limits
/// - Updates automatically when expenses are added

import 'package:cloud_firestore/cloud_firestore.dart';

/// Model class for monthly budget tracking.
/// Monitors category-wise spending limits.
/// This model represents a monthly spending limit for a specific category.
/// It helps users track how much they have spent versus their set limit.
class BudgetModel {
  final String id; // Unique identifier for the budget document
  final String category; // The spending category (e.g., "Food", "Transport")
  final double limitAmount; // The maximum amount allowed for this category
  final double currentSpending; // The actual amount spent so far this month
  final String month; // The month this budget applies to (Format: YYYY-MM)

  BudgetModel({
    required this.id,
    required this.category,
    required this.limitAmount,
    required this.currentSpending,
    required this.month,
  });

  /// Calculates the percentage of the budget consumed.
  /// Returns a value between 0.0 and 1.0.
  double get progress => (currentSpending / limitAmount).clamp(0.0, 1.0);

  /// Helper to determine if the user has exceeded their budget limit.
  bool get isOverBudget => currentSpending > limitAmount;

  /// Calculates the remaining funds available in this budget.
  double get remaining => (limitAmount - currentSpending).clamp(0.0, double.infinity);

  /// Factory constructor to create a BudgetModel from Firestore data.
  factory BudgetModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return BudgetModel(
      id: doc.id,
      category: data['category'] ?? 'General',
      limitAmount: (data['limitAmount'] ?? 0).toDouble(),
      currentSpending: (data['currentSpending'] ?? 0).toDouble(),
      month: data['month'] ?? '',
    );
  }

  /// Converts the budget data into a Map for Firestore storage.
  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'limitAmount': limitAmount,
      'currentSpending': currentSpending,
      'month': month,
    };
  }

  /// Converts the model to JSON for local persistence.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'limitAmount': limitAmount,
      'currentSpending': currentSpending,
      'month': month,
    };
  }

  /// Creates a model instance from a JSON map.
  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'] ?? '',
      category: json['category'] ?? 'General',
      limitAmount: (json['limitAmount'] ?? 0).toDouble(),
      currentSpending: (json['currentSpending'] ?? 0).toDouble(),
      month: json['month'] ?? '',
    );
  }

  /// Returns a copy of the budget with updated fields.
  BudgetModel copyWith({
    String? id,
    String? category,
    double? limitAmount,
    double? currentSpending,
    String? month,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      category: category ?? this.category,
      limitAmount: limitAmount ?? this.limitAmount,
      currentSpending: currentSpending ?? this.currentSpending,
      month: month ?? this.month,
    );
  }
}
