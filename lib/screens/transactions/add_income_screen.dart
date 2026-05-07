/// # Add Income Screen
/// 
/// Form for recording new income transactions.
/// Allows users to track salary, bonus, gifts, and other income sources.
/// 
/// **Input Fields:**
/// 1. **Amount** - Required, decimal format with rupee symbol
/// 2. **Category** - Required, text input (e.g., "Salary", "Bonus", "Gift")
/// 3. **Notes** - Optional, description of income source
/// 
/// **Validation:**
/// - Amount: Required, must be valid number
/// - Category: Required, non-empty text
/// - Format checks for amount parsing
/// 
/// **Functionality:**
/// - Creates TransactionModel with:
///   - Type: 'Income'
///   - Current timestamp as createdAt
/// - Adds to total balance
/// - Saves to Firebase
/// - Shows loading indicator during save
/// - Error handling and validation
/// 
/// **On Success:**
/// - Closes screen and returns to caller
/// - Caller refreshes transaction list
/// - Balance immediately updated

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/budget_provider.dart';

class AddIncomeScreen extends StatefulWidget {
  const AddIncomeScreen({super.key});

  @override
  State<AddIncomeScreen> createState() => _AddIncomeScreenState();
}

class _AddIncomeScreenState extends State<AddIncomeScreen> {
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
        type: 'Income',
        category: categoryController.text.trim(),
        createdAt: DateTime.now(),
      );

      final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);
      await Provider.of<TransactionProvider>(context, listen: false)
          .addTransaction(transaction, budgetProvider);

      if (!mounted) return;
      Navigator.pop(context);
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
        title: const Text("Add Income"),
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
            _buildSectionLabel("Income Source", theme),
            const SizedBox(height: 12),
            TextField(
              controller: categoryController,
              decoration: InputDecoration(
                hintText: "e.g., Salary, Freelance, Bonus",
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
                hintText: "Any additional details...",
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
              child: ElevatedButton(
                onPressed: loading ? null : saveData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Add Income",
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
