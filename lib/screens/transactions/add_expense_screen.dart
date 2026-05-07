/// # Add Expense Screen
/// 
/// Form for recording new expense transactions.
/// Validates input and saves to Firebase with category assignment.
/// 
/// **Input Fields:**
/// 1. **Amount** - Required, decimal format with rupee symbol
/// 2. **Category** - Required, text input (e.g., "Food", "Transport")
/// 3. **Notes** - Optional, multi-line text field
/// 
/// **Validation:**
/// - Amount: Required, must be valid number
/// - Category: Required, non-empty text
/// - Format checks for amount parsing
/// 
/// **Functionality:**
/// - Checks for sufficient balance (totalBalance >= amount)
/// - Creates TransactionModel with:
///   - Type: 'Expense'
///   - Current timestamp as createdAt
/// - Syncs with BudgetProvider to update category budget
/// - Shows loading indicator during save
/// - Error handling with SnackBar messages
/// 
/// **On Success:**
/// - Closes screen and returns to caller
/// - Caller refreshes transaction list
/// - Budget updated automatically
/// 
/// **Error Handling:**
/// - Insufficient balance error
/// - Invalid input errors
/// - Firebase errors
/// - Shows user-friendly messages

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/budget_provider.dart';
import 'receipt_scanner_screen.dart';

/// Form for adding new expense transactions.
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final amountController = TextEditingController();
  final categoryController = TextEditingController();
  final noteController = TextEditingController();
  bool loading = false;

  Future<void> saveData() async {
    if (amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter an amount")),
      );
      return;
    }

    if (categoryController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a category")),
      );
      return;
    }

    final parsedAmount = double.tryParse(amountController.text);
    if (parsedAmount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid amount format")),
      );
      return;
    }

    try {
      setState(() => loading = true);

      final transaction = TransactionModel(
        id: '',
        amount: parsedAmount,
        note: noteController.text.trim(),
        type: 'Expense',
        category: categoryController.text.trim(),
        createdAt: DateTime.now(),
      );

      final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);
      await Provider.of<TransactionProvider>(context, listen: false)
          .addTransaction(transaction, budgetProvider);

      if (!mounted) return;
      Navigator.pop(context);
    } on StateError catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Expense"),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "How much?",
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900),
              decoration: InputDecoration(
                hintText: "0.00",
                prefixText: "₹ ",
                border: InputBorder.none,
                hintStyle: TextStyle(color: theme.colorScheme.outlineVariant),
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionLabel("Expense Category", theme),
            const SizedBox(height: 12),
            TextField(
              controller: categoryController,
              decoration: InputDecoration(
                hintText: "e.g., Food, Transport, Shopping",
                filled: true,
                fillColor: theme.cardTheme.color,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionLabel("Notes (Optional)", theme),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "What was this for?",
                filled: true,
                fillColor: theme.cardTheme.color,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ReceiptScannerScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.camera_alt),
                label: const Text(
                  "Scan Receipt",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: loading ? null : saveData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Add Expense",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text, ThemeData theme) {
    return Text(
      text,
      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
    );
  }

  @override
  void dispose() {
    amountController.dispose();
    categoryController.dispose();
    noteController.dispose();
    super.dispose();
  }
}
