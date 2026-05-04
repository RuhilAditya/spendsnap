import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/transaction_model.dart';

class TransactionProvider with ChangeNotifier {
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;

  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;

  double get totalBalance => totalIncome - totalExpense;

  double get totalIncome {
    return _transactions
        .where((t) => t.type == 'Income')
        .fold(0, (total, item) => total + item.amount);
  }

  double get totalExpense {
    return _transactions
        .where((t) => t.type == 'Expense')
        .fold(0, (total, item) => total + item.amount);
  }

  Future<void> fetchTransactions() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('transactions')
          .orderBy('createdAt', descending: true)
          .get();

      _transactions = snapshot.docs
          .map((doc) => TransactionModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint("Error fetching transactions: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final docRef = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('transactions')
          .add(transaction.toMap());
      
      // Update local state
      final newTransaction = TransactionModel(
        id: docRef.id,
        amount: transaction.amount,
        note: transaction.note,
        type: transaction.type,
        category: transaction.category,
        createdAt: transaction.createdAt,
      );
      _transactions.insert(0, newTransaction);
      notifyListeners();
    } catch (e) {
      debugPrint("Error adding transaction: $e");
      rethrow;
    }
  }
}
