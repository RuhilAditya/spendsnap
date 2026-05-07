/// # Transaction Provider
/// 
/// State management for all financial transactions (income & expenses).
/// Handles Firebase Firestore operations with offline support via local caching.
/// 
/// **Key Responsibilities:**
/// - Fetch transactions from Firebase Firestore
/// - Add new income/expense transactions
/// - Delete transactions with budget sync
/// - Calculate total balance, income, and expenses
/// - Handle offline mode with cached data
/// - Prevent overspending (balance validation)
/// 
/// **Firebase Structure:**
/// users/{uid}/transactions/
///   ├── transaction1 {amount, note, type, category, createdAt}
///   ├── transaction2
///   └── ...
/// 
/// **Offline Support:**
/// - Data cached in SharedPreferences
/// - When offline, loads from cache
/// - Shows offline banner to user
/// - Updates cache whenever data changes
/// 
/// **Integration:**
/// - Works with BudgetProvider to update budgets when expenses added
/// - Notifies listeners on any changes
/// - Validates insufficient balance for expenses

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/transaction_model.dart';
import 'budget_provider.dart';

/// Manages transaction state and Firebase operations.
/// Provides methods for CRUD operations on transactions.
/// This provider manages the lifecycle of transactions, including fetching, adding, and deleting.
/// It interacts with Firebase Firestore and provides local caching for offline use.
class TransactionProvider with ChangeNotifier {
  List<TransactionModel> _transactions = []; // Local list of transactions
  bool _isLoading = false; // Indicates if a fetch operation is ongoing
  bool _isOffline = false; // Indicates if the app is currently in offline mode

  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;

  /// Calculated property: The net balance available to the user.
  double get totalBalance => totalIncome - totalExpense;

  /// Aggregates the total amount from all 'Income' type transactions.
  double get totalIncome {
    return _transactions
        .where((t) => t.type == 'Income')
        .fold(0, (total, item) => total + item.amount);
  }

  /// Aggregates the total amount from all 'Expense' type transactions.
  double get totalExpense {
    return _transactions
        .where((t) => t.type == 'Expense')
        .fold(0, (total, item) => total + item.amount);
  }

  /// Fetches transactions from Firestore for the current authenticated user.
  /// If the network fails, it attempts to load from the local cache.
  Future<void> fetchTransactions() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _isLoading = true;
    _isOffline = false;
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
      
      // Update the local cache for future offline access.
      await _saveCache(user.uid, _transactions);
    } catch (e) {
      debugPrint("Error fetching transactions: $e");
      _isOffline = true;
      
      // Fallback to cached data if Firestore is unreachable.
      final cachedTransactions = await _loadCache(user.uid);
      if (cachedTransactions.isNotEmpty) {
        _transactions = cachedTransactions;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Adds a new transaction. Includes validation for expenses to ensure sufficient balance.
  /// Also triggers budget updates via the BudgetProvider if applicable.
  Future<void> addTransaction(TransactionModel transaction, BudgetProvider? budgetProvider) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Check if user has enough balance before allowing an expense.
    if (transaction.type == 'Expense' && transaction.amount > totalBalance) {
      throw StateError(
        'Insufficient balance. Available balance is ₹${totalBalance.toStringAsFixed(2)}.',
      );
    }

    try {
      // Persist the transaction to Firestore.
      final docRef = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('transactions')
          .add(transaction.toMap());
      
      // If it's an expense, update the category budget usage.
      if (transaction.type == 'Expense' && budgetProvider != null) {
        await budgetProvider.updateBudgetSpending(transaction.category, transaction.amount);
      }

      // Update local state for immediate UI feedback.
      final newTransaction = TransactionModel(
        id: docRef.id,
        amount: transaction.amount,
        note: transaction.note,
        type: transaction.type,
        category: transaction.category,
        createdAt: transaction.createdAt,
      );
      _transactions.insert(0, newTransaction);
      await _saveCache(user.uid, _transactions);
      notifyListeners();
    } catch (e) {
      debugPrint("Error adding transaction: $e");
      rethrow;
    }
  }

  /// Removes a transaction and adjusts the relevant budget spending.
  Future<void> deleteTransaction(String transactionId, {BudgetProvider? budgetProvider}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final txIndex = _transactions.indexWhere((t) => t.id == transactionId);
      TransactionModel? removed;
      if (txIndex != -1) {
        removed = _transactions[txIndex];
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('transactions')
          .doc(transactionId)
          .delete();

      // Reverse the budget impact if the deleted transaction was an expense.
      if (removed != null && removed.type == 'Expense' && budgetProvider != null) {
        await budgetProvider.updateBudgetSpending(removed.category, -removed.amount);
      }

      _transactions.removeWhere((t) => t.id == transactionId);
      await _saveCache(user.uid, _transactions);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting transaction: $e');
      rethrow;
    }
  }

  /// Serializes and saves the transaction list to SharedPreferences.
  Future<void> _saveCache(String userId, List<TransactionModel> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(transactions.map((transaction) => transaction.toJson()).toList());
    await prefs.setString('spendsnap_transactions_$userId', payload);
  }

  /// Retrieves and deserializes the transaction list from local storage.
  Future<List<TransactionModel>> _loadCache(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('spendsnap_transactions_$userId');
    if (cached == null || cached.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(cached) as List<dynamic>;
    return decoded
        .map((item) => TransactionModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
