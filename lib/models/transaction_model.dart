/// # Transaction Model
/// 
/// Represents a single financial transaction (income or expense).
/// This is the fundamental data structure for tracking money flow.
/// 
/// **Fields:**
/// - id: Unique identifier (Firebase doc ID)
/// - amount: Transaction amount in rupees
/// - note: User's note about the transaction
/// - type: Either 'Income' or 'Expense'
/// - category: Category like 'Food', 'Transport', 'Salary', etc.
/// - createdAt: When the transaction occurred
/// 
/// **Usage:**
/// - Displayed in transaction history
/// - Used to calculate total income/expense
/// - Used to populate category-wise analytics
/// - Synced with budget tracking

import 'package:cloud_firestore/cloud_firestore.dart';

/// Model class for financial transactions.
/// Includes methods for Firebase serialization and JSON conversion.
class TransactionModel {
  final String id; // Unique document ID
  final double amount; // Transaction value
  final String note; // Description or note
  final String type; // 'Income' or 'Expense'
  final String category; // e.g., Food, Salary, etc.
  final DateTime createdAt; // Timestamp of transaction

  TransactionModel({
    required this.id,
    required this.amount,
    required this.note,
    required this.type,
    required this.category,
    required this.createdAt,
  });

  /// Factory to convert Firestore DocumentSnapshot into TransactionModel.
  factory TransactionModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return TransactionModel(
      id: doc.id,
      amount: (data['amount'] ?? 0).toDouble(),
      note: data['note'] ?? '',
      type: data['type'] ?? 'Expense',
      category: data['category'] ?? 'General',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  /// Converts model to Map for Firestore storage.
  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'note': note,
      'type': type,
      'category': category,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Converts model to JSON for local caching.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'note': note,
      'type': type,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Factory to create model from JSON (used when loading from cache).
  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      note: json['note'] ?? '',
      type: json['type'] ?? 'Expense',
      category: json['category'] ?? 'General',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}
