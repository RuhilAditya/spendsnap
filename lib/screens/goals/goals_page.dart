/// # Goals Page
/// 
/// Displays all financial goals with progress tracking.
/// Allows users to add, update, and delete goals.
/// 
/// **Features:**
/// - List of all goals with progress bars
/// - Goal emoji and title
/// - Current saved amount
/// - Target amount
/// - Progress percentage
/// - Deadline date
/// - Add goal button (+ icon in header)
/// - Update goal progress (+/- buttons)
/// - Delete goal option
/// - Offline mode support
/// - Pull-to-refresh functionality
/// 
/// **Goal Card Display:**
/// Each goal shows:
/// - Emoji (visual representation)
/// - Title and target amount
/// - Current savings amount and progress %
/// - Linear progress bar
/// - Deadline date
/// - Action buttons (add progress, delete)
/// 
/// **User Actions:**
/// - Add new goal: Click + button -> AddGoalScreen
/// - Update progress: Click + button -> Input amount
/// - Delete goal: Click trash icon -> Confirmation dialog
/// - Refresh: Pull down to refresh from Firebase
/// 
/// **Empty State:**
/// - Shows icon and message when no goals
/// - Offers button to create first goal
/// 
/// **Offline Support:**
/// - Shows banner when offline
/// - Uses cached goals data
/// - Updates cache on changes

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/goal_provider.dart';
import '../../models/goal_model.dart';
import 'add_goal_screen.dart';
import '../../widgets/offline_state_banner.dart';

/// Displays and manages financial goals.
class GoalsPage extends StatefulWidget {
  const GoalsPage({super.key});

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  @override
  void initState() {
    super.initState();
    // Use Future.microtask to ensure that the context is ready before calling fetchGoals
    // This avoids potential "setState() or markNeedsBuild() called during build" errors
    Future.microtask(() =>
        Provider.of<GoalProvider>(context, listen: false).fetchGoals());
  }

  /// Navigates to the AddGoalScreen and refreshes the goals list upon return
  Future<void> _openAddGoalScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddGoalScreen()),
    );

    if (!mounted) return;
    // Refresh goals list to show the newly added goal
    await Provider.of<GoalProvider>(context, listen: false).fetchGoals();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Financial Goals"),
        actions: [
          IconButton(
            onPressed: _openAddGoalScreen,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: Consumer<GoalProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.goals.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              if (provider.isOffline) ...[
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: OfflineStateBanner(),
                ),
                const SizedBox(height: 12),
              ],
              Expanded(
                child: provider.goals.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.flag_outlined, size: 80, color: theme.colorScheme.primary.withValues(alpha: 0.2)),
                            const SizedBox(height: 16),
                            Text(
                              "No goals set yet",
                              style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: _openAddGoalScreen,
                              child: const Text("Set a New Goal"),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => provider.fetchGoals(),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                          itemCount: provider.goals.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 16),
                          itemBuilder: (context, index) {
                            final goal = provider.goals[index];
                            return _buildGoalCard(context, goal, theme);
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Builds a card widget representing an individual financial goal
  Widget _buildGoalCard(BuildContext context, GoalModel goal, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(28),
        border: theme.cardTheme.shape is RoundedRectangleBorder
            ? Border.fromBorderSide((theme.cardTheme.shape as RoundedRectangleBorder).side)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Emoji icon container for visual goal representation
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  goal.emoji ?? "🎯",
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 16),
              // Goal details: Title and Target amount
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    Text(
                      "Target: ₹${goal.targetAmount.toStringAsFixed(0)}",
                      style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 14),
                    ),
                  ],
                ),
              ),
              // Button to quickly add money to this specific goal
              IconButton(
                onPressed: () => _showUpdateDialog(context, goal),
                icon: Icon(Icons.add_rounded, color: theme.colorScheme.primary),
              ),
              // Button to delete the goal with a confirmation check
              IconButton(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Goal'),
                      content: const Text('Are you sure you want to delete this goal?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                        ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    try {
                      await Provider.of<GoalProvider>(context, listen: false).deleteGoal(goal.id);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Goal deleted')));
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to delete goal')));
                    }
                  }
                },
                icon: Icon(Icons.delete_outline_rounded, color: theme.colorScheme.error),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Savings progress text and percentage
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "₹${goal.currentAmount.toStringAsFixed(0)} saved",
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: theme.colorScheme.primary,
                ),
              ),
              Text(
                "${(goal.progress * 100).toStringAsFixed(0)}%",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Visual progress bar showing how much of the target has been reached
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: goal.progress,
              minHeight: 10,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          // Deadline information and status indicators
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 14, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Deadline: ${DateFormat('MMM dd, yyyy').format(goal.deadline)}",
                      style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                    ),
                    // Display remaining time or missed deadline alerts
                    if (!goal.isCompleted)
                      Text(
                        goal.isDeadlinePassed
                            ? "❌ Deadline passed (${goal.daysRemaining.abs()} days ago)"
                            : "⏱️ ${goal.daysRemaining} days remaining",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: goal.isDeadlinePassed
                              ? theme.colorScheme.error
                              : goal.isDeadlineApproaching
                                  ? Colors.orange
                                  : Colors.green,
                        ),
                      ),
                  ],
                ),
              ),
              const Spacer(),
              // Badge to show if the goal has been fully reached
              if (goal.isCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    "✓ Completed",
                    style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Shows a dialog to input an amount to add to the goal's current savings
  void _showUpdateDialog(BuildContext context, GoalModel goal) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Add to ${goal.title}"),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: "Enter amount",
            prefixText: "₹ ",
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(controller.text) ?? 0;
              if (amount > 0) {
                // Update the goal in Firestore via the provider
                Provider.of<GoalProvider>(context, listen: false)
                    .updateGoalProgress(goal.id, amount);
              }
              Navigator.pop(context);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }
}
