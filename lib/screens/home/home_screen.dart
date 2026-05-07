/// # Home Screen (Dashboard)
/// 
/// Main hub of the app with bottom navigation.
/// Contains the dashboard with transaction summary and quick goals overview.
/// 
/// **Navigation Structure:**
/// Bottom Navigation with 5 tabs:
/// 1. **Home (Dashboard)** - Overview of finances
/// 2. **History** - Transaction history
/// 3. **Goals** - Financial goals tracking
/// 4. **Analysis** - Analytics and budgets
/// 5. **Profile** - Settings and user info
/// 
/// **Dashboard Content:**
/// - Balance card (income - expense)
/// - Recent transactions list
/// - Goals summary (scrollable cards)
/// - Budget alerts
/// - Quick add buttons (FAB)
/// 
/// **Floating Action Button:**
/// - Opens bottom sheet with options
/// - Add Income (green)
/// - Add Expense (red)
/// - Positioned bottom-right with padding
/// 
/// **Features:**
/// - Persistent bottom navigation bar
/// - FAB maintains position across tabs
/// - Smooth navigation between tabs
/// - Tab animation
/// 
/// **Theme:**
/// - Rounded bottom nav bar (capsule shape)
/// - Icons with labels
/// - Active tab highlighting
/// - Respects light/dark mode

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';

import '../../providers/budget_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/goal_provider.dart';
import '../../widgets/budget_alerts_panel.dart';
import '../../widgets/goal_summary_card.dart';
import '../../widgets/offline_state_banner.dart';
import '../transactions/transactions_page.dart';
import '../transactions/add_income_screen.dart';
import '../transactions/add_expense_screen.dart';
import '../analytics/analytics_page.dart';
import '../goals/goals_page.dart';
import '../profile/profile_screen.dart';

/// Main home screen with bottom navigation.
/// Acts as the hub for all app features.
/// The main screen of the application that manages navigation between different feature pages.
/// It uses a BottomNavigationBar to switch between Home, History, Goals, Analysis, and Profile.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() =>
      _HomeScreenState();
}

class _HomeScreenState
    extends State<HomeScreen> {
  // Keeps track of the currently selected tab index.
  int currentIndex = 0;
  
  // Controls the visibility of the FAB and Bottom Bar (for scroll-to-hide behavior).
  bool _isChromeVisible = true;

  // List of main feature pages available in the app.
  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();
    // Initialize the pages and provide callbacks for cross-page navigation.
    pages = [
      DashboardPage(
        onViewAllTransactions: () => setState(() => currentIndex = 1),
        onViewAllGoals: () => setState(() => currentIndex = 2)
      ),
      const TransactionsPage(),
      const GoalsPage(),
      const AnalyticsPage(),
      const ProfilePage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Allows the body to flow behind the bottom navigation bar.
      body: NotificationListener<ScrollNotification>(
        // Listen for scroll events to show/hide UI elements (FAB/BottomBar).
        onNotification: (notification) {
          if (notification.metrics.axis != Axis.vertical) return false;
          if (notification is UserScrollNotification) {
            // Hide UI elements when scrolling down, show when scrolling up.
            if (notification.direction == ScrollDirection.forward && _isChromeVisible) {
              setState(() => _isChromeVisible = false);
            } else if (notification.direction == ScrollDirection.reverse && !_isChromeVisible) {
              setState(() => _isChromeVisible = true);
            }
          }
          // Ensure UI is visible when at the top of the scroll.
          if (notification is ScrollEndNotification && notification.metrics.pixels <= 0 && !_isChromeVisible) {
            setState(() => _isChromeVisible = true);
          }
          return false;
        },
        child: pages[currentIndex],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: IgnorePointer(
        ignoring: !_isChromeVisible,
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          offset: _isChromeVisible ? Offset.zero : const Offset(0, 2.4),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 220),
            opacity: _isChromeVisible ? 1 : 0,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 29, right: 4),
              child: FloatingActionButton(
          onPressed: () async {
            // Displays a bottom sheet to let the user choose between adding Income or Expense.
            showModalBottomSheet(
              context: context,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              builder: (context) => Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Add Transaction',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        // Option to add Income.
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              Navigator.pop(context);
                              await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const AddIncomeScreen()),
                              );
                              if (!mounted) return;
                              // Refresh data after adding.
                              await Provider.of<TransactionProvider>(context, listen: false).fetchTransactions();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.green.withValues(alpha: 0.3), width: 1.5),
                              ),
                              child: Column(
                                children: [
                                  Icon(Icons.add_rounded, color: Colors.green, size: 28),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Add Income',
                                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Option to add Expense.
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              Navigator.pop(context);
                              await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
                              );
                              if (!mounted) return;
                              // Refresh data after adding.
                              await Provider.of<TransactionProvider>(context, listen: false).fetchTransactions();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.red.withValues(alpha: 0.3), width: 1.5),
                              ),
                              child: Column(
                                children: [
                                  Icon(Icons.remove_rounded, color: Colors.red, size: 28),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Add Expense',
                                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
          child: const Icon(Icons.add),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: AnimatedSlide(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        offset: _isChromeVisible ? Offset.zero : const Offset(0, 1.8),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 240),
          opacity: _isChromeVisible ? 1 : 0,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SafeArea(
              top: false,
              child: Container(
                height: 74,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildNavItem(0, Icons.home_rounded, "Home"),
                    _buildNavItem(1, Icons.list_alt_rounded, "History"),
                    _buildNavItem(2, Icons.flag_rounded, "Goals"),
                    _buildNavItem(3, Icons.analytics_rounded, "Analysis"),
                    _buildNavItem(4, Icons.person_rounded, "Profile"),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Helper method to build custom navigation items for the Bottom Bar.
  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = currentIndex == index;
    final color = isSelected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5);

    return InkWell(
      onTap: () => setState(() => currentIndex = index),
      borderRadius: BorderRadius.circular(35),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: isSelected
            ? BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            if (isSelected)
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The main dashboard view providing a summary of the user's financial status.
class DashboardPage extends StatefulWidget {
  final VoidCallback onViewAllTransactions;
  final VoidCallback onViewAllGoals;
  const DashboardPage({super.key, required this.onViewAllTransactions, required this.onViewAllGoals});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    // Fetch initial data from all providers when the dashboard is loaded.
    // Future.microtask ensures the fetch happens after the first build frame,
    // avoiding issues with calling notifyListeners during build.
    Future.microtask(() async {
      final txProvider = Provider.of<TransactionProvider>(context, listen: false);
      final goalProvider = Provider.of<GoalProvider>(context, listen: false);
      final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);
      
      // Concurrently (sort of) start fetching all necessary dashboard data.
      await txProvider.fetchTransactions();
      await goalProvider.fetchGoals();
      await budgetProvider.fetchBudgets();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("SpendSnap"),
        actions: [
          // Theme toggle button to switch between Light and Dark modes.
          IconButton(
            onPressed: () {
              Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
            },
            icon: Icon(
              Provider.of<ThemeProvider>(context).isDark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
        ],
      ),
      // Consumer listens for changes in TransactionProvider and rebuilds the UI.
      body: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          // Show a loading spinner if data is being fetched and none exists yet.
          if (provider.isLoading && provider.transactions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // RefreshIndicator allows the user to pull down to refresh the transaction list.
          return RefreshIndicator(
            onRefresh: () => provider.fetchTransactions(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Display a banner if any of the main data providers are in an offline state.
                  if (Provider.of<TransactionProvider>(context, listen: false).isOffline ||
                      Provider.of<GoalProvider>(context, listen: false).isOffline ||
                      Provider.of<BudgetProvider>(context, listen: false).isOffline) ...[
                    const OfflineStateBanner(),
                    const SizedBox(height: 16),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Overview",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      // A small indicator showing overall goal progress.
                      _buildMiniGoal(context),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // The main balance card with a gradient background.
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: theme.brightness == Brightness.light
                            ? [const Color(0xFF7C3AED), const Color(0xFF6366F1)]
                            : [const Color(0xFF7C3AED), const Color(0xFF8B5CF6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: theme.colorScheme.primary.withValues(alpha: 0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "Total Balance",
                          style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "₹${provider.totalBalance.toStringAsFixed(2)}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1,
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Horizontal summary for Income and Expense.
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _summaryItem(
                                "Income",
                                "₹${provider.totalIncome.toStringAsFixed(2)}",
                                Icons.south_west_rounded,
                                Colors.greenAccent[400]!,
                              ),
                              Container(width: 1, height: 30, color: Colors.white12),
                              _summaryItem(
                                "Expense",
                                "₹${provider.totalExpense.toStringAsFixed(2)}",
                                Icons.north_east_rounded,
                                Colors.orangeAccent[100]!,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildQuickAddButtons(context),
                  const SizedBox(height: 32),
                  _buildBudgetAlertsSection(context),
                  const SizedBox(height: 32),
                  _buildGoalsSection(context),
                  const SizedBox(height: 32),
                  // Recent Transactions Header with "See All" navigation.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Recent Transactions",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      TextButton(
                        onPressed: widget.onViewAllTransactions,
                        child: const Text("See All"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (provider.transactions.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40.0),
                        child: Text("No transactions yet"),
                      ),
                    )
                  else
                    // Only show the 5 most recent transactions on the dashboard.
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: provider.transactions.length > 5
                          ? 5
                          : provider.transactions.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final tx = provider.transactions[index];
                        final isIncome = tx.type == "Income";
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                            ),
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: (isIncome ? Colors.green : Colors.red)
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isIncome ? Icons.add_rounded : Icons.remove_rounded,
                                color: isIncome ? Colors.green : Colors.red,
                              ),
                            ),
                            title: Text(
                              tx.category,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(tx.note),
                            trailing: Text(
                              "${isIncome ? "+" : "-"}₹${tx.amount}",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: isIncome ? Colors.green : Colors.red,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Displays the budget alerts panel which highlights budgets nearing their limits.
  Widget _buildBudgetAlertsSection(BuildContext context) {
    return Consumer<BudgetProvider>(
      builder: (context, provider, child) {
        return BudgetAlertsPanel(budgets: provider.budgets);
      },
    );
  }

  /// Displays a horizontally scrollable list of current financial goals.
  Widget _buildGoalsSection(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, provider, child) {
        if (provider.goals.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Your Goals",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: widget.onViewAllGoals,
                  child: const Text("View All"),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 130,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: provider.goals.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) => GoalSummaryCard(goal: provider.goals[index]),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Calculates and displays a small percentage badge for overall goal progress.
  Widget _buildMiniGoal(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, provider, child) {
        if (provider.goals.isEmpty) return const SizedBox.shrink();
        final totalTarget = provider.goals.fold<double>(0, (sum, goal) => sum + goal.targetAmount);
        final totalCurrent = provider.goals.fold<double>(0, (sum, goal) => sum + goal.currentAmount);
        final completion = totalTarget == 0 ? 0.0 : (totalCurrent / totalTarget).clamp(0.0, 1.0);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🎯", style: TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Text(
                "${(completion * 100).toStringAsFixed(0)}%",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.secondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Large, accessible buttons for quickly recording a new transaction.
  Widget _buildQuickAddButtons(BuildContext context) {
    return Row(
      children: [
        // Quick add Income button.
        Expanded(
          child: GestureDetector(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddIncomeScreen()),
              );
              if (!mounted) return;
              // Refresh the dashboard after returning from the add screen.
              await Provider.of<TransactionProvider>(context, listen: false).fetchTransactions();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green.withValues(alpha: 0.3), width: 1.5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_rounded, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    "Add Income",
                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Quick add Expense button.
        Expanded(
          child: GestureDetector(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
              );
              if (!mounted) return;
              // Refresh the dashboard after returning from the add screen.
              await Provider.of<TransactionProvider>(context, listen: false).fetchTransactions();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3), width: 1.5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.remove_rounded, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    "Add Expense",
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// A helper widget to display a single summary metric (like Income or Expense).
  Widget _summaryItem(String title, String amount, IconData icon, Color iconColor) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor, size: 16),
            const SizedBox(width: 4),
            Text(
              title,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          amount,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
