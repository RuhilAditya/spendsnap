import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String id;
  final double amount;
  final String note;
  final String type; // 'Income' or 'Expense'
  final String category;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.note,
    required this.type,
    required this.category,
    required this.createdAt,
  });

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

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'note': note,
      'type': type,
      'category': category,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
