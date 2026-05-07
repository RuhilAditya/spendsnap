/// # Transactions History Page
/// 
/// Displays complete history of income and expense transactions.
/// Allows deletion with confirmation dialog.
/// 
/// **Features:**
/// - List of all transactions sorted by date (newest first)
/// - Transaction type indicator (Income/Expense)
/// - Category, date, amount, and note display
/// - Color coding (green for income, red for expense)
/// - Popup menu for delete action
/// - Confirmation dialog before deletion
/// - FAB to quick-add transactions
/// - Offline mode banner
/// 
/// **Transaction Display:**
/// Each transaction shows:
/// - Icon indicating type (+ for income, - for expense)
/// - Category name (bold)
/// - Date in DD/MM/YYYY format
/// - Amount in rupees with proper formatting
/// - User's note
/// - Delete button
/// 
/// **User Actions:**
/// - View all transactions
/// - Delete transaction with confirmation
/// - Add new income/expense via FAB
/// - Navigate to Add screens
/// - Refresh on return from add screen
/// 
/// **State Management:**
/// - Watches TransactionProvider for changes
/// - Updates automatically when transactions change
/// - Loading state while fetching
/// - Empty state when no transactions

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/budget_provider.dart';
import '../../widgets/offline_state_banner.dart';

/// Displays transaction history with ability to delete.
class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Transactions"),
      ),
      // Use Consumer to listen for updates from the TransactionProvider
      // The builder function is re-executed whenever notifyListeners() is called in the provider
      body: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          // Display a loading indicator if the data is still being fetched from Firestore
          // and we don't have any cached data to show yet
          if (provider.isLoading && provider.transactions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // Show a banner if the app is currently in offline mode
              // This helps explain to the user why they might see cached data
              if (provider.isOffline) ...[
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: OfflineStateBanner(),
                ),
                const SizedBox(height: 12),
              ],
              Expanded(
                child: provider.transactions.isEmpty
                    ? const Center(child: Text("No Transactions Yet"))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                        itemCount: provider.transactions.length,
                        // Add spacing between list items for better visual separation
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final tx = provider.transactions[index];
                          final isIncome = tx.type == "Income";

                          return Container(
                            // Style the card using the app's theme settings
                            decoration: BoxDecoration(
                              color: theme.cardTheme.color,
                              borderRadius: BorderRadius.circular(24),
                              border: theme.cardTheme.shape is RoundedRectangleBorder
                                  ? Border.fromBorderSide((theme.cardTheme.shape as RoundedRectangleBorder).side)
                                  : null,
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                // Use a semi-transparent background color based on transaction type
                                decoration: BoxDecoration(
                                  color: (isIncome ? Colors.green : Colors.red).withValues(alpha: 0.1),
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
                              subtitle: Text(
                                // Format the date and display the user's personal note
                                "${tx.createdAt.day}/${tx.createdAt.month}/${tx.createdAt.year} • ${tx.note}",
                                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    // Prefix amount with + or - based on income/expense
                                    "${isIncome ? "+" : "-"}₹${tx.amount.toStringAsFixed(2)}",
                                    style: TextStyle(
                                      color: isIncome ? Colors.green : Colors.red,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Action menu for specific transaction operations
                                  PopupMenuButton<String>(
                                    onSelected: (value) async {
                                      if (value == 'delete') {
                                        // Confirm deletion before proceeding to prevent accidental data loss
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: const Text('Delete Transaction'),
                                            content: const Text('Are you sure you want to delete this transaction?'),
                                            actions: [
                                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                              ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                                            ],
                                          ),
                                        );
                                        if (confirm == true) {
                                          try {
                                            // Execute deletion in the provider
                                            // Pass budgetProvider as well so that the monthly budget can be updated
                                            await Provider.of<TransactionProvider>(context, listen: false)
                                                .deleteTransaction(tx.id, budgetProvider: Provider.of<BudgetProvider>(context, listen: false));
                                            if (!mounted) return;
                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaction deleted')));
                                          } catch (e) {
                                            if (!mounted) return;
                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to delete transaction')));
                                          }
                                        }
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(value: 'delete', child: Text('Delete')),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

