/// # Goal Summary Card Widget
/// 
/// Displays a compact goal progress card.
/// Shows goal title, emoji, current savings, and progress bar.
/// 
/// **Information Displayed:**
/// - Goal emoji (e.g., 🎯)
/// - Goal title (truncated if long)
/// - Current savings amount (in rupees)
/// - Progress percentage
/// - Linear progress indicator
/// 
/// **Size:**
/// - Fixed width: 200px
/// - Used in horizontal scrollable lists
/// 
/// **Usage:**
/// - Home screen goals section
/// - Horizontal scrollable goal overview
/// - Shows quick snapshot of goal progress
/// 
/// **Styling:**
/// - Uses card theme from app
/// - Primary color for progress bar
/// - Respects light/dark theme

import 'package:flutter/material.dart';
import '../models/goal_model.dart';

/// Displays a compact card showing goal progress.
class GoalSummaryCard extends StatelessWidget {
  final GoalModel goal;
  const GoalSummaryCard({super.key, required this.goal});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Ensure the progress value stays within the 0.0 to 1.0 range for the progress indicator
    final targetProgress = goal.progress.clamp(0.0, 1.0);
    
    return Container(
      width: 200,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        border: theme.cardTheme.shape is RoundedRectangleBorder
            ? Border.fromBorderSide((theme.cardTheme.shape as RoundedRectangleBorder).side)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top section showing the goal identifier emoji and name
          Row(
            children: [
              Text(goal.emoji ?? "🎯", style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  goal.title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Use TweenAnimationBuilder to animate the progress bar filling up when the card appears
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: targetProgress),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, animatedProgress, child) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Numeric progress representation
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "₹${goal.currentAmount.toStringAsFixed(0)}",
                        style: TextStyle(fontWeight: FontWeight.w900, color: theme.colorScheme.primary),
                      ),
                      Text(
                        "${(animatedProgress * 100).toStringAsFixed(0)}%",
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Visual progress bar with color-coding based on deadline status
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: animatedProgress,
                      minHeight: 6,
                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                      color: goal.isDeadlinePassed
                          ? theme.colorScheme.error
                          : goal.isDeadlineApproaching
                              ? Colors.orange
                              : theme.colorScheme.primary,
                    ),
                  ),
                  // Deadline indicator text
                  if (!goal.isCompleted)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        goal.isDeadlinePassed
                            ? "Overdue"
                            : "${goal.daysRemaining}d left",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: goal.isDeadlinePassed
                              ? theme.colorScheme.error
                              : goal.isDeadlineApproaching
                                  ? Colors.orange
                                  : Colors.green,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
