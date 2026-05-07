# SpendSnap - Complete Project Documentation

## 📱 Project Overview

**SpendSnap** is a comprehensive personal finance management application built with **Flutter** and **Firebase**. It helps users track income, expenses, set budgets, and achieve financial goals.

### 🎯 Key Features
- **Transaction Tracking**: Record income and expenses with categories
- **Budget Management**: Set monthly spending limits per category with alerts
- **Financial Goals**: Create and track progress towards savings targets
- **Analytics & Reports**: Visualize spending patterns with charts and export CSV reports
- **Offline Support**: Full offline access with automatic cache sync
- **Dark/Light Theme**: Themeable UI with persistent preferences
- **Authentication**: Secure login via email/password or Google Sign-In

---

## 🏗️ Project Architecture

### Technology Stack
```
Frontend Framework: Flutter (Dart)
State Management: Provider Pattern
Backend: Firebase (Firestore + Authentication)
Local Storage: SharedPreferences
UI Components: Material Design 3
Charts: FL Chart
Date Handling: Intl package
Sharing: Share Plus
```

### Folder Structure
```
lib/
├── main.dart                           # App entry point & theme configuration
├── firebase_options.dart              # Firebase configuration
├── models/                            # Data models
│   ├── transaction_model.dart        # Transaction data structure
│   ├── goal_model.dart              # Goal data structure
│   └── budget_model.dart            # Budget data structure
├── providers/                         # State management
│   ├── transaction_provider.dart     # Transaction state & logic
│   ├── goal_provider.dart           # Goal state & logic
│   ├── budget_provider.dart         # Budget state & logic
│   └── theme_provider.dart          # Theme state (light/dark)
├── services/                          # Business logic services
│   └── monthly_report_service.dart   # Report generation
├── widgets/                           # Reusable UI components
│   ├── app_logo.dart               # App branding logo
│   ├── offline_state_banner.dart   # Offline indicator
│   ├── goal_summary_card.dart      # Goal progress card
│   └── budget_alerts_panel.dart    # Budget alerts display
└── screens/                           # Full page screens
    ├── splash/
    │   └── splash_screen.dart       # Launch/routing screen
    ├── auth/
    │   └── auth_screen.dart         # Login & registration
    ├── home/
    │   └── home_screen.dart         # Main navigation hub
    ├── transactions/
    │   ├── transactions_page.dart   # Transaction history
    │   ├── add_transaction_screen.dart
    │   ├── add_income_screen.dart   # Record income
    │   ├── add_expense_screen.dart  # Record expense
    │   └── edit_transaction_screen.dart
    ├── goals/
    │   ├── goals_page.dart          # Financial goals list
    │   └── add_goal_screen.dart     # Create new goal
    ├── analytics/
    │   └── analytics_page.dart      # Analytics & budgets
    └── profile/
        └── profile_screen.dart      # User settings
```

---

## 📊 Data Models

### 1. TransactionModel
```dart
class TransactionModel {
  String id;              // Firebase document ID
  double amount;          // Transaction amount
  String note;            // User's description
  String type;            // 'Income' or 'Expense'
  String category;        // Category (Food, Transport, etc.)
  DateTime createdAt;     // When transaction occurred
}
```
**Usage**: Tracks all money inflow/outflow

### 2. GoalModel
```dart
class GoalModel {
  String id;              // Firebase document ID
  String title;           // Goal name
  double targetAmount;    // Total to save
  double currentAmount;   // Amount saved so far
  String category;        // Goal category
  DateTime deadline;      // Target completion date
  String? emoji;          // Visual representation
  
  double get progress;    // 0.0 to 1.0
  bool get isCompleted;   // currentAmount >= targetAmount
}
```
**Usage**: Tracks financial targets with deadlines

### 3. BudgetModel
```dart
class BudgetModel {
  String id;              // Firebase document ID
  String category;        // Spending category
  double limitAmount;     // Monthly limit
  double currentSpending; // Amount spent this month
  String month;           // 'YYYY-MM' format
  
  double get progress;    // 0.0 to 1.0
  bool get isOverBudget;  // currentSpending > limitAmount
  double get remaining;   // Unspent amount
}
```
**Usage**: Monitors spending limits with alerts

---

## 🔄 State Management (Provider Pattern)

### How Provider Works in SpendSnap

The app uses the **Provider** pattern for reactive state management:

```dart
// In main.dart, all providers are registered
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => ThemeProvider()),
    ChangeNotifierProvider(create: (_) => TransactionProvider()),
    ChangeNotifierProvider(create: (_) => GoalProvider()),
    ChangeNotifierProvider(create: (_) => BudgetProvider()),
  ],
  child: const SpendSnapApp(),
);
```

### Provider Flow

1. **Provider** holds state (data)
2. **Widgets** watch providers using `Consumer` or `Provider.of()`
3. **Provider** calls `notifyListeners()` when data changes
4. **Widgets** rebuild automatically with new data

### Example: Adding Transaction
```
1. User fills form & taps "Save"
2. TransactionProvider.addTransaction() called
3. Data saved to Firebase
4. Local cache updated
5. notifyListeners() called
6. All listening widgets rebuild
7. UI shows new transaction
```

---

## 🔐 Firebase Integration

### Firestore Database Structure
```
users/
├── {uid}/
│   ├── transactions/
│   │   ├── tx001 {amount, type, category, note, createdAt}
│   │   └── tx002 {...}
│   ├── goals/
│   │   ├── goal001 {title, targetAmount, currentAmount, deadline, emoji}
│   │   └── goal002 {...}
│   └── budgets/
│       ├── budget001 {category, limitAmount, currentSpending, month}
│       └── budget002 {...}
```

### Authentication Flow
```
1. User clicks "Login" or "Google Sign-In"
2. Firebase authenticates user
3. User UID obtained from FirebaseAuth
4. All subsequent queries use user.uid
5. Data isolated per user (security)
```

### Offline Support
```
Online Flow:
  1. Fetch from Firebase
  2. Save to local cache (SharedPreferences)
  3. Display data

Offline Flow:
  1. Firebase query fails
  2. Load from local cache
  3. Show offline banner
  4. Display cached data
  5. Auto-sync when back online
```

---

## 📱 Screen Navigation Flow

```
Splash Screen (2 seconds)
    ↓
Is User Logged In?
├─→ YES → Home Screen
│         (Dashboard)
│         ├─ Tab 1: Home/Dashboard
│         ├─ Tab 2: Transactions History
│         ├─ Tab 3: Goals
│         ├─ Tab 4: Analytics
│         └─ Tab 5: Profile
│
└─→ NO → Auth Screen
         (Login/Register)
         ├─ Email/Password
         └─ Google Sign-In
```

### Key Screens

#### **Splash Screen**
- Displays app logo for 2 seconds
- Checks Firebase authentication
- Routes to Auth or Home based on login status

#### **Auth Screen**
- Email/Password login & registration
- Google Sign-In via OAuth
- Error handling with messages

#### **Home Screen (Dashboard)**
- Balance overview
- Recent transactions
- Goals summary
- Bottom navigation (5 tabs)
- Floating action button (add transaction)

#### **Transactions Page**
- List of all transactions
- Newest first sorting
- Delete with confirmation
- Color-coded (green/red)
- Empty state handling

#### **Goals Page**
- All financial goals with progress
- Add goal button
- Update progress (+ button)
- Delete goal option
- Empty state with prompt

#### **Analytics Page**
- Budget alerts panel
- Budget progress bars
- Expense breakdown pie chart
- Income vs Expense bar chart
- Set budget button
- Share monthly report button

#### **Profile Screen**
- User email display
- Dark mode toggle
- Sign out button

---

## 💡 Key Features Explained

### 1. Transaction Management
**Process:**
1. User records Income or Expense
2. TransactionProvider validates balance
3. Saves to Firebase
4. Updates BudgetProvider if expense
5. Cache updated

**Balance Formula:**
```
Balance = Total Income - Total Expense
```

### 2. Budget Tracking
**Features:**
- Set limit per category per month
- Auto-reset monthly (based on YYYY-MM)
- Track spending in real-time
- Alert when:
  - Over budget (red)
  - At risk (80%+ orange)
- Remaining budget calculation

### 3. Financial Goals
**Workflow:**
1. User sets target amount & deadline
2. Updates progress over time
3. Shows percentage complete
4. Deadline tracked
5. Completion status calculated

### 4. Analytics & Reports
**Dashboard Shows:**
- Budget status by category
- Expense breakdown by category (pie)
- Income vs Expense trend
- Over-budget alerts
- Monthly report generation (CSV)

### 5. Offline Support
**Mechanism:**
- All data cached locally
- Detects network errors
- Shows offline banner
- Uses cached data
- Auto-syncs when online

---

## 🎨 Theming System

### Light Theme
- Primary: Indigo (#4F46E5)
- Secondary: Pink (#EC4899)
- Background: Light gray (#F8FAFC)
- Text: Dark (#0F172A)

### Dark Theme
- Primary: Light Indigo (#6366F1)
- Secondary: Light Pink (#F472B6)
- Background: Very dark navy (#020617)
- Text: Light (#F8FAFC)

**Theme Toggle:**
- ThemeProvider manages isDark boolean
- Toggle in Profile screen
- App rebuilds with new colors
- Can be persisted (enhancement)

---

## 🔄 Data Flow Example: Adding Expense

```
User fills "Add Expense" form:
├─ Amount: 500
├─ Category: "Food"
└─ Note: "Lunch"
    ↓
saveData() function called
    ↓
Validation checks:
├─ Amount required? ✓
├─ Category required? ✓
├─ Valid number format? ✓
└─ Balance sufficient? ✓
    ↓
TransactionProvider.addTransaction()
    ├─ Create TransactionModel
    ├─ Save to Firebase
    ├─ Update BudgetProvider
    │   └─ Update Food category spending
    ├─ Add to local _transactions list
    ├─ Save to cache (SharedPreferences)
    └─ Call notifyListeners()
    ↓
Home screen rebuilds
    ├─ Balance updated
    ├─ New transaction appears
    └─ Food budget updated
    ↓
Navigation.pop() - Close form
    ↓
Transaction history refreshed
```

---

## 🚀 How to Use This App

### 1. **First Launch**
   - See Splash screen (2 seconds)
   - Redirected to Auth screen
   - Create account or login

### 2. **Dashboard**
   - View current balance
   - See recent transactions
   - Quick goal overview

### 3. **Add Transaction**
   - Click FAB button
   - Choose Income or Expense
   - Fill form (amount, category, note)
   - Save

### 4. **View Transactions**
   - Go to History tab
   - See all transactions
   - Delete by tapping menu

### 5. **Create Goal**
   - Go to Goals tab
   - Click + button
   - Set target & deadline
   - Save

### 6. **Track Budgets**
   - Go to Analytics tab
   - Set monthly limits
   - Monitor spending
   - See alerts

### 7. **Export Report**
   - Go to Analytics
   - Click share icon
   - Get CSV report
   - Share via email

---

## ⚠️ Error Handling

### Common Errors & Handling

| Error | Cause | Solution |
|-------|-------|----------|
| "Insufficient balance" | Expense > Balance | Reduce amount or add income |
| Firebase errors | Network issues | Show offline banner, use cache |
| "Please enter amount" | Empty field | Validate inputs |
| Authentication failed | Wrong credentials | Retry login |

---

## 📝 Code Comments Guide

Every file includes detailed comments:
- **File headers**: Project overview and key features
- **Class descriptions**: Purpose and usage
- **Method documentation**: Logic flow and parameters
- **Inline comments**: Explain complex logic

---

## 🔧 Enhancement Ideas

1. **Edit Transactions**: Allow modification after creation
2. **Recurring Transactions**: Set up automatic transactions
3. **Analytics Export**: More export formats (PDF, Excel)
4. **Notifications**: Budget alerts and goal reminders
5. **Search & Filter**: Advanced transaction search
6. **Multiple Accounts**: Support multiple users in one device
7. **Data Sync**: iCloud/Google Drive backup
8. **Biometric**: Fingerprint/Face ID login
9. **Categories UI**: Visual category picker
10. **Wealth Metrics**: Net worth tracking

---

## 📚 Learning Resources

- **Flutter**: https://flutter.dev
- **Firebase**: https://firebase.google.com
- **Provider Package**: https://pub.dev/packages/provider
- **Dart Language**: https://dart.dev

---

## 📄 License & Credits

- Built with Flutter & Firebase
- Open source for educational purposes
- Material Design 3 by Google

---

**Last Updated**: May 2024
**For**: Educational Presentation & Understanding
