# SpendSnap Architecture & Code Patterns Guide

## 🎯 Understanding the Code Structure

This guide explains the key architectural patterns and code concepts used throughout SpendSnap.

---

## 1️⃣ Model Layer (Data Structures)

### What Are Models?
Models are **data structures** that represent real-world entities. They're used to:
- Define data shape and fields
- Convert between formats (Firebase → Dart → JSON)
- Calculate derived properties

### Example: TransactionModel
```dart
class TransactionModel {
  final String id;           // unique identifier
  final double amount;       // money value
  final String type;         // 'Income' or 'Expense'
  final DateTime createdAt;  // when it happened
  
  // Convert from Firebase Firestore
  factory TransactionModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return TransactionModel(
      id: doc.id,
      amount: (data['amount'] ?? 0).toDouble(),
      type: data['type'] ?? 'Expense',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
  
  // Convert to Firebase format
  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'type': type,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
```

**Key Methods:**
- `fromFirestore()` - Convert Firestore document to model
- `toMap()` - Convert model to Firestore format
- `toJson()` / `fromJson()` - JSON serialization
- `copyWith()` - Create modified copy

---

## 2️⃣ Provider Layer (State Management)

### What Is Provider?
Provider is a **reactive state management** package that:
- Holds app state (data)
- Notifies widgets when data changes
- Automatically rebuilds UI

### How It Works
```
Provider holds state → Widgets watch provider → 
Provider.notifyListeners() → Widgets rebuild
```

### Example: TransactionProvider
```dart
class TransactionProvider with ChangeNotifier {
  List<TransactionModel> _transactions = [];
  
  // Public getter to access transactions
  List<TransactionModel> get transactions => _transactions;
  
  // Fetch from Firebase
  Future<void> fetchTransactions() async {
    try {
      // Get data from Firebase
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('transactions')
          .get();
      
      // Convert to models
      _transactions = snapshot.docs
          .map((doc) => TransactionModel.fromFirestore(doc))
          .toList();
      
      // Tell all listeners to rebuild
      notifyListeners();
    } catch (e) {
      // Handle error
    }
  }
  
  // Add new transaction
  Future<void> addTransaction(TransactionModel transaction) async {
    try {
      // Save to Firebase
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('transactions')
          .add(transaction.toMap());
      
      // Update local state
      _transactions.add(transaction);
      
      // Notify listeners
      notifyListeners();
    } catch (e) {
      // Handle error
    }
  }
}
```

### Using Provider in Widgets

**Method 1: Consumer (Reactive)**
```dart
Consumer<TransactionProvider>(
  builder: (context, transactionProvider, child) {
    // Rebuilds when transactionProvider changes
    return Text('Balance: ${transactionProvider.totalBalance}');
  },
)
```

**Method 2: Provider.of (Manual)**
```dart
final provider = Provider.of<TransactionProvider>(context);
return Text('Balance: ${provider.totalBalance}');
```

**Method 3: Listen False (One-time)**
```dart
final provider = Provider.of<TransactionProvider>(context, listen: false);
await provider.fetchTransactions(); // Doesn't rebuild
```

---

## 3️⃣ Firebase Integration

### Authentication Flow
```dart
// Check if user is logged in
final user = FirebaseAuth.instance.currentUser;
if (user == null) {
  // Go to login screen
} else {
  // User is authenticated
  String uid = user.uid;
}
```

### Firestore Operations

**Read (Fetch)**
```dart
// Get all transactions for current user
final snapshot = await FirebaseFirestore.instance
    .collection('users')
    .doc(userId)
    .collection('transactions')
    .orderBy('createdAt', descending: true)
    .get();

// Convert to models
List<Transaction> transactions = snapshot.docs
    .map((doc) => TransactionModel.fromFirestore(doc))
    .toList();
```

**Write (Create)**
```dart
// Add new transaction
final docRef = await FirebaseFirestore.instance
    .collection('users')
    .doc(userId)
    .collection('transactions')
    .add({
      'amount': 500,
      'type': 'Expense',
      'createdAt': Timestamp.now(),
    });

// Get auto-generated ID
String transactionId = docRef.id;
```

**Update**
```dart
// Update existing document
await FirebaseFirestore.instance
    .collection('users')
    .doc(userId)
    .collection('transactions')
    .doc(transactionId)
    .update({'amount': 600});
```

**Delete**
```dart
// Delete document
await FirebaseFirestore.instance
    .collection('users')
    .doc(userId)
    .collection('transactions')
    .doc(transactionId)
    .delete();
```

### Firestore Transactions (Atomic Operations)
```dart
// Use transactions for consistency
await FirebaseFirestore.instance.runTransaction((transaction) async {
  final docRef = FirebaseFirestore.instance.collection('budgets').doc(id);
  final snapshot = await transaction.get(docRef);
  
  // Read current value
  double current = snapshot.data()?['spending'] ?? 0;
  
  // Update atomically
  transaction.update(docRef, {'spending': current + 100});
});
```

---

## 4️⃣ Offline Support (Caching)

### How Offline Mode Works
```dart
Future<void> fetchTransactions() async {
  try {
    // Try to get from Firebase
    final snapshot = await FirebaseFirestore.instance...get();
    _transactions = snapshot.docs.map(...).toList();
    
    // Cache locally
    await _saveCache(_transactions);
    
  } catch (e) {
    // Firebase failed, load from cache
    _isOffline = true;
    _transactions = await _loadCache();
  }
  
  notifyListeners();
}

// Save to SharedPreferences
Future<void> _saveCache(List<TransactionModel> transactions) async {
  final prefs = await SharedPreferences.getInstance();
  final json = jsonEncode(
    transactions.map((t) => t.toJson()).toList()
  );
  await prefs.setString('cached_transactions', json);
}

// Load from SharedPreferences
Future<List<TransactionModel>> _loadCache() async {
  final prefs = await SharedPreferences.getInstance();
  final json = prefs.getString('cached_transactions');
  
  if (json == null) return [];
  
  final List<dynamic> decoded = jsonDecode(json);
  return decoded
      .map((item) => TransactionModel.fromJson(item))
      .toList();
}
```

---

## 5️⃣ Balance Calculation Logic

### How Total Balance is Calculated
```dart
class TransactionProvider {
  // Calculate total income (filter + sum)
  double get totalIncome {
    return _transactions
        .where((t) => t.type == 'Income')    // Filter only income
        .fold(0, (total, item) =>            // Sum them
          total + item.amount
        );
  }
  
  // Calculate total expenses (same pattern)
  double get totalExpense {
    return _transactions
        .where((t) => t.type == 'Expense')
        .fold(0, (total, item) =>
          total + item.amount
        );
  }
  
  // Net balance = Income - Expense
  double get totalBalance => totalIncome - totalExpense;
}
```

**Functional Programming Used:**
- `where()` - Filter items
- `fold()` - Reduce to single value (sum)

---

## 6️⃣ Budget Tracking System

### Monthly Budget Scoping
```dart
// Get current month in YYYY-MM format
String get _currentMonth => DateFormat('yyyy-MM').format(DateTime.now());

// Fetch only this month's budgets
Future<void> fetchBudgets() async {
  final snapshot = await FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .collection('budgets')
      .where('month', isEqualTo: _currentMonth)  // Only current month
      .get();
  
  _budgets = snapshot.docs
      .map((doc) => BudgetModel.fromFirestore(doc))
      .toList();
}

// Budgets auto-reset when month changes!
```

### Budget-Transaction Sync
```dart
// When expense added:
Future<void> addTransaction(TransactionModel transaction) async {
  // Save transaction
  await firestore...add(transaction.toMap());
  
  // If expense: update budget
  if (transaction.type == 'Expense') {
    await budgetProvider.updateBudgetSpending(
      transaction.category,
      transaction.amount,
    );
  }
}

// This keeps budget spending in sync automatically
```

---

## 7️⃣ Goal Progress Tracking

### Computed Properties
```dart
class GoalModel {
  final double targetAmount;
  final double currentAmount;
  
  // Calculate progress (0.0 to 1.0)
  double get progress {
    double ratio = currentAmount / targetAmount;
    return ratio.clamp(0.0, 1.0); // Keep between 0 and 1
  }
  
  // Check if completed
  bool get isCompleted => currentAmount >= targetAmount;
}

// Usage in UI:
LinearProgressIndicator(
  value: goal.progress,  // 0.0 to 1.0
  minHeight: 10,
)
Text('${(goal.progress * 100).toStringAsFixed(0)}%')
```

---

## 8️⃣ Navigation Patterns

### Bottom Tab Navigation
```dart
class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;
  late final List<Widget> pages;
  
  @override
  void initState() {
    super.initState();
    pages = [
      DashboardPage(),
      TransactionsPage(),
      GoalsPage(),
      AnalyticsPage(),
      ProfilePage(),
    ];
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => setState(() => currentIndex = index),
        items: [...],
      ),
    );
  }
}
```

### Screen Navigation
```dart
// Push to new screen
await Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => AddExpenseScreen()),
);

// Pop current screen
Navigator.pop(context);

// Replace screen
Navigator.pushReplacement(
  context,
  MaterialPageRoute(builder: (_) => HomeScreen()),
);
```

---

## 9️⃣ Error Handling Patterns

### Try-Catch Pattern
```dart
Future<void> saveData() async {
  try {
    // Attempt operation
    setState(() => loading = true);
    await provider.addTransaction(transaction);
    
    // Success
    Navigator.pop(context);
    
  } on StateError catch (e) {
    // Handle specific errors (insufficient balance)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.message)),
    );
    
  } on FirebaseException catch (e) {
    // Handle Firebase errors
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.message ?? 'Error occurred')),
    );
    
  } catch (e) {
    // Handle unexpected errors
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Unknown error: $e')),
    );
  }
}
```

---

## 🔟 Key Code Patterns

### Pattern 1: Builder Pattern
```dart
factory TransactionModel.fromFirestore(DocumentSnapshot doc) {
  Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
  return TransactionModel(
    id: doc.id,
    amount: (data['amount'] ?? 0).toDouble(),
    // ...
  );
}
```
**Purpose**: Convert external format to internal model

### Pattern 2: Getters for Computed Values
```dart
double get totalBalance => totalIncome - totalExpense;
bool get isOverBudget => currentSpending > limitAmount;
```
**Purpose**: Calculate values on-demand without storing

### Pattern 3: Functional Programming (Filter + Map + Fold)
```dart
double get totalIncome => _transactions
    .where((t) => t.type == 'Income')     // Filter
    .fold(0, (total, item) =>             // Reduce/Sum
      total + item.amount
    );
```
**Purpose**: Functional approach to data aggregation

### Pattern 4: Copy-With for Immutability
```dart
GoalModel copyWith({
  String? title,
  double? currentAmount,
  // ...
}) {
  return GoalModel(
    title: title ?? this.title,
    currentAmount: currentAmount ?? this.currentAmount,
    // ...
  );
}
```
**Purpose**: Create modified copies maintaining immutability

### Pattern 5: Consumer for Reactive UI
```dart
Consumer<TransactionProvider>(
  builder: (context, provider, child) {
    return ListView.builder(
      itemCount: provider.transactions.length,
      itemBuilder: (context, index) {
        return TransactionTile(provider.transactions[index]);
      },
    );
  },
)
```
**Purpose**: Automatically rebuild when provider changes

---

## 📊 Data Flow Diagram

```
┌─────────────┐
│ User Action │  (Tap button, enter form)
└──────┬──────┘
       │
       ▼
┌──────────────────┐
│ Screen/Widget    │  (Captures input, validates)
└──────┬───────────┘
       │
       ▼
┌──────────────────┐
│ Provider Method  │  (Business logic)
├──────────────────┤
├─ Validation      │
├─ Firebase Call   │
├─ Cache Update    │
└──────┬───────────┘
       │
       ▼
┌──────────────────┐
│ notifyListeners()│  (Announce change)
└──────┬───────────┘
       │
       ▼
┌──────────────────┐
│ Consumer Rebuild │  (Update UI)
└──────────────────┘
```

---

## 🎓 Learning Tips

1. **Start with Models**: Understand data structures first
2. **Understand Providers**: Learn state management
3. **Firebase Basics**: Master CRUD operations
4. **Offline Support**: See caching in action
5. **Navigation**: Follow screen routing
6. **Error Handling**: See real error patterns
7. **Code Patterns**: Identify reusable patterns

---

## 📝 Common Gotchas

### 1. Forgetting to call notifyListeners()
```dart
// ❌ Wrong - UI won't update
_transactions.add(transaction);

// ✅ Correct - UI updates
_transactions.add(transaction);
notifyListeners();
```

### 2. Not using listen: false for one-time operations
```dart
// ❌ Bad - Rebuilds unnecessarily
final provider = Provider.of<TransactionProvider>(context);
await provider.fetchTransactions();

// ✅ Good - No unnecessary rebuild
final provider = Provider.of<TransactionProvider>(
  context,
  listen: false,
);
await provider.fetchTransactions();
```

### 3. Forgetting to check user authentication
```dart
// ❌ Will crash if user is null
final uid = FirebaseAuth.instance.currentUser.uid;

// ✅ Safe check
final user = FirebaseAuth.instance.currentUser;
if (user == null) return;
String uid = user.uid;
```

---

**Master these concepts and you'll understand the entire SpendSnap codebase!** 🚀
