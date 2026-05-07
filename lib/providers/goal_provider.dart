/// # Goal Provider
/// 
/// Manages financial goals state and Firebase operations.
/// Enables users to set and track progress towards financial targets.
/// 
/// **Key Responsibilities:**
/// - Fetch all user goals from Firestore
/// - Add new financial goals
/// - Update goal progress (increment savings)
/// - Delete completed or cancelled goals
/// - Sort goals by deadline
/// - Handle offline mode with caching
/// 
/// **Firebase Structure:**
/// users/{uid}/goals/
///   ├── goal1 {title, targetAmount, currentAmount, category, deadline, emoji}
///   ├── goal2
///   └── ...
/// 
/// **Features:**
/// - Automatic sorting by deadline
/// - Progress calculation (0.0 to 1.0)
/// - Completion status tracking
/// - Emoji-based visualization
/// - Cached offline support
/// 
/// **Usage Example:**
/// - User sets goal: "Save ₹50,000 for laptop"
/// - Progress updated when income added
/// - Shows in Goals page with progress bar
/// - Displayed in Analytics page as snapshot

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/goal_model.dart';

/// Manages financial goals state and operations.
/// Enables tracking progress towards savings targets.
/// This provider manages the state and business logic for user goals.
/// It handles interaction with Firestore and maintains a local list of goals.
class GoalProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  List<GoalModel> _goals = []; // Internal list of user goals.
  bool _isLoading = false; // Tracks if an async operation is in progress.
  bool _isOffline = false; // Indicates if data was loaded from cache due to no network.

  List<GoalModel> get goals => _goals;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;

  // Helper to get the current user's unique ID from Firebase Auth.
  String? get _userId => _auth.currentUser?.uid;

  /// Sorts the internal goals list by their deadline date.
  void _sortGoals() {
    _goals.sort((a, b) => a.deadline.compareTo(b.deadline));
  }

  /// Fetches the user's goals from Firestore, ordered by deadline.
  /// If the fetch fails, it attempts to load previously cached goals.
  Future<void> fetchGoals() async {
    if (_userId == null) return;
    _isLoading = true;
    _isOffline = false;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('goals')
          .orderBy('deadline')
          .get();

      _goals = snapshot.docs.map((doc) => GoalModel.fromFirestore(doc)).toList();
      // Cache the fetched goals for offline access.
      await _saveCache(_userId!, _goals);
    } catch (e) {
      debugPrint('Error fetching goals: $e');
      _isOffline = true;
      // Load from local storage if network request fails.
      final cachedGoals = await _loadCache(_userId!);
      if (cachedGoals.isNotEmpty) {
        _goals = cachedGoals;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Adds a new goal to the user's collection in Firestore and updates the local state.
  Future<void> addGoal(GoalModel goal) async {
    if (_userId == null) return;
    try {
      final docRef = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('goals')
          .add(goal.toMap());

      // Add to local list and sort to maintain UI order.
      _goals.add(goal.copyWith(id: docRef.id));
      _sortGoals();
      await _saveCache(_userId!, _goals);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding goal: $e');
      rethrow;
    }
  }

  /// Increments the current saved amount for a specific goal.
  /// Uses a Firestore transaction to ensure data consistency.
  Future<void> updateGoalProgress(String goalId, double amount) async {
    if (_userId == null) return;
    try {
      final docRef = _firestore
          .collection('users')
          .doc(_userId)
          .collection('goals')
          .doc(goalId);
      
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);
        if (!snapshot.exists) return;
        
        // Read current amount and add the new contribution.
        double current = (snapshot.data()?['currentAmount'] ?? 0).toDouble();
        transaction.update(docRef, {'currentAmount': current + amount});
      });

      // Update the local list so the UI reflects the change immediately.
      final goalIndex = _goals.indexWhere((goal) => goal.id == goalId);
      if (goalIndex != -1) {
        _goals[goalIndex] = _goals[goalIndex].copyWith(
          currentAmount: _goals[goalIndex].currentAmount + amount,
        );
        _sortGoals();
        await _saveCache(_userId!, _goals);
        notifyListeners();
      } else {
        // Fallback: re-fetch all if local update fails.
        await fetchGoals();
      }
    } catch (e) {
      debugPrint('Error updating goal: $e');
      rethrow;
    }
  }

  /// Permanently removes a goal from Firestore and the local list.
  Future<void> deleteGoal(String goalId) async {
    if (_userId == null) return;
    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('goals')
          .doc(goalId)
          .delete();

      _goals.removeWhere((goal) => goal.id == goalId);
      await _saveCache(_userId!, _goals);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting goal: $e');
      rethrow;
    }
  }

  /// Helper to serialize and save goals to SharedPreferences.
  Future<void> _saveCache(String userId, List<GoalModel> goals) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(goals.map((goal) => goal.toJson()).toList());
    await prefs.setString('spendsnap_goals_$userId', payload);
  }

  /// Helper to load and deserialize goals from SharedPreferences.
  Future<List<GoalModel>> _loadCache(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('spendsnap_goals_$userId');
    if (cached == null || cached.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(cached) as List<dynamic>;
    return decoded
        .map((item) => GoalModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
