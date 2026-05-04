import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/goal_model.dart';

class GoalProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  List<GoalModel> _goals = [];
  bool _isLoading = false;

  List<GoalModel> get goals => _goals;
  bool get isLoading => _isLoading;

  String? get _userId => _auth.currentUser?.uid;

  Future<void> fetchGoals() async {
    if (_userId == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('goals')
          .orderBy('deadline')
          .get();

      _goals = snapshot.docs.map((doc) => GoalModel.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Error fetching goals: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addGoal(GoalModel goal) async {
    if (_userId == null) return;
    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('goals')
          .add(goal.toMap());
      await fetchGoals();
    } catch (e) {
      debugPrint('Error adding goal: $e');
    }
  }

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
        
        double current = (snapshot.data()?['currentAmount'] ?? 0).toDouble();
        transaction.update(docRef, {'currentAmount': current + amount});
      });
      
      await fetchGoals();
    } catch (e) {
      debugPrint('Error updating goal: $e');
    }
  }

  Future<void> deleteGoal(String goalId) async {
    if (_userId == null) return;
    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('goals')
          .doc(goalId)
          .delete();
      await fetchGoals();
    } catch (e) {
      debugPrint('Error deleting goal: $e');
    }
  }
}
