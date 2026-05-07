/// # Goal Model
/// 
/// Represents a financial goal (e.g., "Save for laptop", "Emergency fund").
/// Goals track progress towards financial targets with deadlines.
/// 
/// **Fields:**
/// - id: Unique identifier
/// - title: Goal name (e.g., "New MacBook")
/// - targetAmount: Total amount to save
/// - currentAmount: Amount saved so far
/// - category: Goal category (Savings, Travel, Tech, etc.)
/// - deadline: Target completion date
/// - emoji: Visual representation (e.g., 🎯, ✈️)
/// 
/// **Computed Properties:**
/// - progress: Percentage of goal completed (0.0 to 1.0)
/// - isCompleted: Whether currentAmount >= targetAmount
/// 
/// **Usage:**
/// - Displayed in Goals page with progress bars
/// - Tracked over time to show financial planning

import 'package:cloud_firestore/cloud_firestore.dart';

/// Model class representing a financial goal.
/// Includes progress tracking and completion status.
/// This class defines the structure of a Financial Goal in the application.
/// It encapsulates all necessary data to track saving progress over time.
class GoalModel {
  final String id; // Unique document ID from Firestore
  final String title; // The name of the goal (e.g., "Holiday Fund")
  final double targetAmount; // The total money the user wants to save
  final double currentAmount; // The current amount of money saved towards this goal
  final String category; // The category for grouping goals
  final DateTime deadline; // The date by which the goal should be reached
  final String? emoji; // A visual icon to represent the goal

  GoalModel({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.currentAmount,
    required this.category,
    required this.deadline,
    this.emoji,
  });

  /// Logic to calculate the progress towards the goal.
  /// returns a double between 0.0 (0%) and 1.0 (100%).
  double get progress => (currentAmount / targetAmount).clamp(0.0, 1.0);
  
  /// Helper to check if the goal has been fully met.
  bool get isCompleted => currentAmount >= targetAmount;
  
  /// Determines how many days are left until the set deadline.
  int get daysRemaining {
    final now = DateTime.now();
    return deadline.difference(now).inDays;
  }
  
  /// Returns true if the deadline is within the next week (7 days).
  bool get isDeadlineApproaching => daysRemaining > 0 && daysRemaining <= 7;
  
  /// Returns true if the current date is past the goal's deadline.
  bool get isDeadlinePassed => daysRemaining < 0;

  /// Factory constructor to transform Firestore data into a GoalModel object.
  factory GoalModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return GoalModel(
      id: doc.id,
      title: data['title'] ?? '',
      targetAmount: (data['targetAmount'] ?? 0).toDouble(),
      currentAmount: (data['currentAmount'] ?? 0).toDouble(),
      category: data['category'] ?? 'General',
      deadline: (data['deadline'] as Timestamp).toDate(),
      emoji: data['emoji'],
    );
  }

  /// Converts the model instance into a Map for storage in Firestore.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'category': category,
      'deadline': Timestamp.fromDate(deadline),
      'emoji': emoji,
    };
  }

  /// Converts the model to a JSON format for local storage or sharing.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'category': category,
      'deadline': deadline.toIso8601String(),
      'emoji': emoji,
    };
  }

  /// Creates a GoalModel from a JSON map (used for loading from local cache).
  factory GoalModel.fromJson(Map<String, dynamic> json) {
    return GoalModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      targetAmount: (json['targetAmount'] ?? 0).toDouble(),
      currentAmount: (json['currentAmount'] ?? 0).toDouble(),
      category: json['category'] ?? 'General',
      deadline: DateTime.tryParse(json['deadline'] ?? '') ?? DateTime.now(),
      emoji: json['emoji'],
    );
  }

  /// Implementation of the 'Prototype' pattern to create a modified copy of the model.
  /// Useful for state updates in providers.
  GoalModel copyWith({
    String? id,
    String? title,
    double? targetAmount,
    double? currentAmount,
    String? category,
    DateTime? deadline,
    String? emoji,
  }) {
    return GoalModel(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      category: category ?? this.category,
      deadline: deadline ?? this.deadline,
      emoji: emoji ?? this.emoji,
    );
  }
}
