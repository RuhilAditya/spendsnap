/// # Budget Provider
/// 
/// Manages monthly spending budgets per category.
/// Tracks spending against limits and triggers alerts.
/// 
/// **Key Responsibilities:**
/// - Fetch current month's budgets from Firestore
/// - Create/update budget limits per category
/// - Update spending when transactions added
/// - Auto-reset budgets monthly (YYYY-MM based)
/// - Calculate progress and remaining budget
/// - Handle offline mode
/// 
/// **Firebase Structure:**
/// users/{uid}/budgets/
///   ├── budget1 {category: 'Food', limitAmount: 5000, currentSpending: 2340, month: '2024-01'}
///   ├── budget2 {category: 'Transport', ...}
///   └── ...
/// 
/// **Key Features:**
/// - Monthly scoping: New budgets created each month automatically
/// - Automatic spending updates from TransactionProvider
/// - Over-budget detection (currentSpending > limitAmount)
/// - At-risk alerts (when progress >= 0.8)
/// - Firestore transactions for consistency
/// 
/// **Integration:**
/// - Called by TransactionProvider when expenses added
/// - Displayed in Analytics page with progress bars
/// - Used by BudgetAlertsPanel for critical alerts

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/budget_model.dart';

/// Manages monthly budget state and operations.
/// Tracks spending against category limits.
/// This provider manages the user's monthly budgets for different categories.
/// It tracks spending against limits and ensures data is synced with Firestore.
class BudgetProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  List<BudgetModel> _budgets = []; // Internal list of budgets for the current month
  bool _isLoading = false;
  bool _isOffline = false;

  List<BudgetModel> get budgets => _budgets;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;

  // Helper to get the current user's unique ID.
  String? get _userId => _auth.currentUser?.uid;

  // Formats the current date to YYYY-MM to scope budgets to the current month.
  String get _currentMonth => DateFormat('yyyy-MM').format(DateTime.now());

  /// Retrieves the budgets for the current month from Firestore.
  /// Falls back to local cache if the user is offline.
  Future<void> fetchBudgets() async {
    if (_userId == null) return;
    _isLoading = true;
    _isOffline = false;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('budgets')
          .where('month', isEqualTo: _currentMonth)
          .get();

      _budgets = snapshot.docs.map((doc) => BudgetModel.fromFirestore(doc)).toList();
      await _saveCache(_userId!, _budgets);
    } catch (e) {
      debugPrint('Error fetching budgets: $e');
      _isOffline = true;
      final cachedBudgets = await _loadCache(_userId!);
      if (cachedBudgets.isNotEmpty) {
        _budgets = cachedBudgets;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sets or updates a budget limit for a specific category.
  Future<void> setBudget(String category, double limitAmount) async {
    if (_userId == null) return;
    try {
      final collection = _firestore
          .collection('users')
          .doc(_userId)
          .collection('budgets');
      
      // Check if a budget for this category and month already exists.
      final existing = await collection
          .where('category', isEqualTo: category)
          .where('month', isEqualTo: _currentMonth)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        // Update existing budget limit.
        await existing.docs.first.reference.update({'limitAmount': limitAmount});
      } else {
        // Create a new budget record if none exists.
        await collection.add({
          'category': category,
          'limitAmount': limitAmount,
          'currentSpending': 0.0,
          'month': _currentMonth,
        });
      }
      await fetchBudgets();
    } catch (e) {
      debugPrint('Error setting budget: $e');
    }
  }

  /// Updates the current spending amount for a category.
  /// This is typically called when a transaction is added or deleted.
  Future<void> updateBudgetSpending(String category, double amount) async {
    if (_userId == null) return;
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('budgets')
          .where('category', isEqualTo: category)
          .where('month', isEqualTo: _currentMonth)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final docRef = snapshot.docs.first.reference;
        // Use a transaction to ensure atomic updates to the spending total.
        await _firestore.runTransaction((transaction) async {
          final docSnapshot = await transaction.get(docRef);
          if (!docSnapshot.exists) return;
          double current = (docSnapshot.data()?['currentSpending'] ?? 0).toDouble();
          transaction.update(docRef, {'currentSpending': current + amount});
        });
        await fetchBudgets();
      }
    } catch (e) {
      debugPrint('Error updating budget spending: $e');
    }
  }

  /// Deletes a budget by its document ID.
  Future<void> deleteBudget(String budgetId) async {
    if (_userId == null) return;
    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('budgets')
          .doc(budgetId)
          .delete();

      _budgets.removeWhere((budget) => budget.id == budgetId);
      await _saveCache(_userId!, _budgets);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting budget: $e');
      rethrow;
    }
  }

  /// Saves the current list of budgets to local storage for offline use.
  Future<void> _saveCache(String userId, List<BudgetModel> budgets) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(budgets.map((budget) => budget.toJson()).toList());
    await prefs.setString('spendsnap_budgets_$userId', payload);
  }

  /// Loads the budget list from local storage.
  Future<List<BudgetModel>> _loadCache(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('spendsnap_budgets_$userId');
    if (cached == null || cached.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(cached) as List<dynamic>;
    return decoded
        .map((item) => BudgetModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
