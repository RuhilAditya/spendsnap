# SpendSnap - Teacher's Quick Reference

## 🎯 Project Summary (One Page Overview)

**SpendSnap** is a **Flutter + Firebase financial management app** that helps users track income, expenses, budgets, and goals with **offline support**.

---

## 📱 What the App Does

| Feature | Purpose |
|---------|---------|
| **Transactions** | Record income/expenses with categories and notes |
| **Budgets** | Set monthly spending limits per category with alerts |
| **Goals** | Track savings progress toward financial targets |
| **Analytics** | Visualize spending patterns with charts |
| **Offline Mode** | Full functionality without internet using cached data |
| **Themes** | Dark/Light mode toggle |
| **Authentication** | Secure login via email or Google |

---

## 🏗️ Architecture at a Glance

### Technology Stack
```
Frontend: Flutter (Dart language)
Backend: Firebase (Firestore database + Auth)
State Mgmt: Provider pattern
Local Cache: SharedPreferences
Charts: FL Chart library
```

### Folder Organization
```
lib/
├── models/           → Data structures (Transaction, Goal, Budget)
├── providers/        → State management (using Provider pattern)
├── services/         → Business logic (report generation)
├── widgets/          → Reusable UI components
└── screens/          → Full pages (Auth, Home, Transactions, etc.)
```

---

## 🔄 Core Concepts

### 1. **Models** (Data Structures)
- **TransactionModel**: Income/expense records with amount, category, date
- **GoalModel**: Savings targets with deadline and progress tracking
- **BudgetModel**: Monthly spending limits per category

### 2. **Providers** (State Management)
- Hold app state (transactions, goals, budgets, theme)
- Notify widgets when data changes
- Automatically rebuild UI with new data

**Example Flow:**
```
User adds expense → Provider.addTransaction() 
→ Save to Firebase → Update local state 
→ notifyListeners() → UI rebuilds with new transaction
```

### 3. **Firebase Integration**
- **Authentication**: Secure login with email or Google
- **Firestore**: Cloud database for transactions, goals, budgets
- **User Data**: Isolated per user (uid-based collections)

### 4. **Offline Support**
- Cache all data locally (SharedPreferences)
- When offline: Load from cache, show offline banner
- When online: Sync with Firebase automatically

---

## 📊 Data Flow Example: Adding Expense

```
┌─────────────────────────────────────────────┐
│ User clicks "Add Expense" button            │
└────────────────┬────────────────────────────┘
                 │
┌────────────────▼────────────────────────────┐
│ AddExpenseScreen (Form)                     │
├─────────────────────────────────────────────┤
│ Inputs:                                     │
│ - Amount: 500                               │
│ - Category: "Food"                          │
│ - Note: "Lunch"                             │
└────────────────┬────────────────────────────┘
                 │
┌────────────────▼────────────────────────────┐
│ Validation                                  │
├─────────────────────────────────────────────┤
│ ✓ Amount not empty?                         │
│ ✓ Valid number?                             │
│ ✓ Category entered?                         │
│ ✓ Balance sufficient? (500 <= totalBalance) │
└────────────────┬────────────────────────────┘
                 │
┌────────────────▼────────────────────────────┐
│ TransactionProvider.addTransaction()        │
├─────────────────────────────────────────────┤
│ 1. Create TransactionModel                  │
│ 2. Save to Firebase                         │
│ 3. Update Budget (Food category)            │
│ 4. Add to local _transactions list          │
│ 5. Save to local cache                      │
│ 6. notifyListeners()                        │
└────────────────┬────────────────────────────┘
                 │
┌────────────────▼────────────────────────────┐
│ UI Updates Automatically                    │
├─────────────────────────────────────────────┤
│ - New transaction appears in history        │
│ - Balance decreases by 500                  │
│ - Food budget spending increases            │
│ - Screen closes, return to home             │
└─────────────────────────────────────────────┘
```

---

## 🎨 Screen Navigation

```
┌─────────────────┐
│ Splash Screen   │ (2 seconds, checks login)
└────────┬────────┘
         │
    Is Logged In?
     /        \
    YES       NO
    /           \
┌──────────┐  ┌──────────┐
│  HOME    │  │  AUTH    │
│ SCREEN   │  │ SCREEN   │
└────┬─────┘  └────┬─────┘
     │             │
     │ (Login)     │
     ├─────────────┤
     │
┌────▼──────────────────┐
│ HOME SCREEN           │
│ (Bottom Navigation)   │
├───────────────────────┤
│ ├─ Dashboard          │
│ ├─ Transactions       │
│ ├─ Goals              │
│ ├─ Analytics          │
│ └─ Profile            │
└───────────────────────┘
```

---

## 💡 Key Algorithms

### Balance Calculation
```dart
totalIncome = sum of all 'Income' transactions
totalExpense = sum of all 'Expense' transactions
balance = totalIncome - totalExpense
```

### Goal Progress
```dart
progress = currentAmount / targetAmount (0.0 to 1.0)
isCompleted = (currentAmount >= targetAmount)
```

### Budget Status
```dart
spent% = (currentSpending / limitAmount) * 100
isOverBudget = (currentSpending > limitAmount)
alert = "Healthy" if spent% < 80%
      = "At Risk" if 80% <= spent% <= 100%
      = "Over Budget" if spent% > 100%
```

---

## 🔐 Security & Privacy

- **Firebase Authentication**: Secure user login
- **User Isolation**: Each user only sees their own data
- **Offline Caching**: Data cached securely on device
- **No Sensitive Data**: Passwords handled by Firebase

---

## 📈 Balance Formula

```
                    ┌────────────────────┐
                    │  TRANSACTION LIST  │
                    └────────┬───────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
        ▼                    ▼                    ▼
    ┌────────┐          ┌────────┐          ┌────────┐
    │ Income │          │ Income │          │Expense │
    │ +1000  │          │ +500   │          │ -300   │
    └────────┘          └────────┘          └────────┘
        │                    │                    │
        └────────────────────┴────────────────────┘
                             │
        ┌────────────────────┴─────────────────────┐
        │                                          │
    ┌───▼────┐                                ┌───▼────┐
    │ Total  │                                │ Total  │
    │ Income │                                │Expense │
    │ 1500   │                                │  300   │
    └───┬────┘                                └────┬───┘
        │                                          │
        └──────────────────┬───────────────────────┘
                           │
                    ┌──────▼──────┐
                    │   BALANCE   │
                    │  1500-300   │
                    │  = 1200     │
                    └─────────────┘
```

---

## 🔄 Provider Pattern Explained

```dart
// 1. Provider holds state
class TransactionProvider with ChangeNotifier {
  List<TransactionModel> _transactions = [];
  List<TransactionModel> get transactions => _transactions;
}

// 2. Widget watches provider
Consumer<TransactionProvider>(
  builder: (context, provider, child) {
    return ListView(
      children: provider.transactions,
    );
  },
)

// 3. Provider notifies listeners
_transactions.add(newTransaction);
notifyListeners(); // ← Triggers rebuild

// 4. Widget automatically updates with new data
```

---

## 📊 Firebase Collection Structure

```
Database: Firestore
            │
        ┌───┴────┐
        │ users  │
        └───┬────┘
            │
    ┌───────┼────────┬─────────┐
    │       │        │         │
    ▼       ▼        ▼         ▼
 {uid}  transactions goals   budgets
    │       │        │
    ├─tx1 ├─goal1  ├─budget1
    ├─tx2 ├─goal2  └─budget2
    └─tx3 └─goal3
```

---

## 🎓 What Students Learn

1. **State Management**: Provider pattern for reactive UI
2. **Database Design**: Firestore collections and queries
3. **Offline-First**: Caching for offline functionality
4. **Authentication**: Firebase Auth integration
5. **Data Modeling**: Converting between formats
6. **Error Handling**: Real-world error scenarios
7. **UI/UX**: Material Design 3 principles
8. **Code Organization**: Clean architecture

---

## 🚀 Running the App

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run

# Build for release
flutter build apk
```

---

## 📝 File Locations Reference

| Component | Location |
|-----------|----------|
| App Config | `lib/main.dart` |
| Firebase Setup | `lib/firebase_options.dart` |
| Models | `lib/models/*.dart` |
| Providers | `lib/providers/*.dart` |
| Screens | `lib/screens/**/*.dart` |
| Widgets | `lib/widgets/*.dart` |
| Services | `lib/services/*.dart` |

---

## ✨ Key Features to Highlight

1. **Full CRUD Operations**: Create, Read, Update, Delete transactions
2. **Real-time Sync**: Changes sync across devices instantly
3. **Offline Support**: Works without internet
4. **Budget Alerts**: Visual warnings for over-budget categories
5. **Goal Tracking**: Progress bars show savings toward targets
6. **Monthly Reports**: Export transactions as CSV
7. **Dark Mode**: Toggle between themes
8. **Responsive UI**: Works on all screen sizes

---

## 🎯 Project Complexity

- **Beginner Skills Needed**: Basic Dart, Flutter widgets
- **Intermediate Skills**: State management, Firebase
- **Advanced Skills**: Offline caching, error handling, architecture

---

## 💻 Lines of Code Summary

- **Models**: ~150 lines
- **Providers**: ~400 lines  
- **Screens**: ~1500 lines
- **Widgets**: ~400 lines
- **Services**: ~100 lines
- **Total**: ~2550 lines (well-organized, highly commented)

---

## 🔗 Resources for Presentation

1. **Show Live Demo**: Open app on emulator/device
2. **Highlight Features**: Add transaction, view balance, set budget
3. **Show Code**: Explain model-provider-screen pattern
4. **Discuss Architecture**: Firebase + Provider + offline support
5. **Explain Data Flow**: How transactions flow through the app

---

## ❓ Common Questions

**Q: How does offline mode work?**
A: Data is cached locally using SharedPreferences. When offline, the app loads from cache. When online, it syncs with Firebase.

**Q: How is user data secured?**
A: Each user is isolated by their unique Firebase UID. Users only see their own transactions.

**Q: Can I extend this app?**
A: Yes! Suggestions: Edit transactions, recurring transactions, export to PDF, notifications, fingerprint login.

**Q: How does budget tracking work?**
A: Budgets are scoped to YYYY-MM (monthly). When expenses are added, the budget spending is updated automatically. Alerts trigger at 80% and 100%.

---

**For Questions or Clarification**: Refer to PROJECT_DOCUMENTATION.md and ARCHITECTURE_GUIDE.md

**All code includes detailed comments for easy understanding!** 📚
