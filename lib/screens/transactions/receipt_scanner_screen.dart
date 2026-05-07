/// # Receipt Scanner Screen
/// 
/// Allows users to scan receipts using device camera or pick from gallery.
/// Extracts transaction details (amount, category, vendor) and creates transaction.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/receipt_scanning_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/budget_provider.dart';
import '../../models/transaction_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReceiptScannerScreen extends StatefulWidget {
  const ReceiptScannerScreen({super.key});

  @override
  State<ReceiptScannerScreen> createState() => _ReceiptScannerScreenState();
}

class _ReceiptScannerScreenState extends State<ReceiptScannerScreen> {
  late TextEditingController _amountController;
  late TextEditingController _noteController;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _scanFromCamera(BuildContext context) async {
    final provider = Provider.of<ReceiptScanningProvider>(context, listen: false);
    final success = await provider.scanFromCamera();

    if (success && mounted) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        provider.prepareTransactionFromReceipt(user.uid);
        _populateFields(provider);
        _showReceiptPreview();
      }
    } else if (mounted && provider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error!)),
      );
    }
  }

  Future<void> _scanFromGallery(BuildContext context) async {
    final provider = Provider.of<ReceiptScanningProvider>(context, listen: false);
    final success = await provider.scanFromGallery();

    if (success && mounted) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        provider.prepareTransactionFromReceipt(user.uid);
        _populateFields(provider);
        _showReceiptPreview();
      }
    } else if (mounted && provider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error!)),
      );
    }
  }

  void _populateFields(ReceiptScanningProvider provider) {
    if (provider.lastScannedReceipt != null) {
      final receipt = provider.lastScannedReceipt!;
      if (receipt.detectedAmount != null) {
        _amountController.text = receipt.detectedAmount!.toStringAsFixed(2);
      }
      if (receipt.vendor != null) {
        _noteController.text = receipt.vendor!;
      }
      if (receipt.suggestedCategory != null) {
        _selectedCategory = receipt.suggestedCategory;
      }
    }
  }

  void _showReceiptPreview() {
    final provider = Provider.of<ReceiptScanningProvider>(context, listen: false);
    final receipt = provider.lastScannedReceipt;

    if (receipt == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _buildReceiptPreviewSheet(context, provider),
    );
  }

  Widget _buildReceiptPreviewSheet(
    BuildContext context,
    ReceiptScanningProvider provider,
  ) {
    final theme = Theme.of(context);
    final receipt = provider.lastScannedReceipt!;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (context, scrollController) => SingleChildScrollView(
        controller: scrollController,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Receipt Details',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Amount Field
              Text(
                'Amount',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: '0.00',
                  prefixText: '₹ ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Category Dropdown
              Text(
                'Category',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                items: provider.getAvailableCategories().map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedCategory = value);
                },
                decoration: InputDecoration(
                  hintText: 'Select category',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Note/Vendor Field
              Text(
                'Description',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Add any notes about this transaction',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Extracted Text Preview
              if (receipt.extractedText.isNotEmpty) ...[
                ExpansionTile(
                  title: Text(
                    'Extracted Text',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        receipt.extractedText,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],

              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      provider.clearScannedReceipt();
                      if (mounted) {
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _saveTransaction(context, provider),
                    icon: const Icon(Icons.check),
                    label: const Text('Save Transaction'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveTransaction(
    BuildContext context,
    ReceiptScanningProvider scanProvider,
  ) async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    final category = _selectedCategory;
    if (category == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not authenticated')),
      );
      return;
    }

    try {
      // Create transaction from scanned data
      final transaction = TransactionModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        amount: amount,
        note: _noteController.text.isEmpty
            ? 'Scanned from receipt'
            : _noteController.text,
        type: 'Expense',
        category: category,
        createdAt: DateTime.now(),
      );

      // Save transaction
      final transactionProvider =
          Provider.of<TransactionProvider>(context, listen: false);
      final budgetProvider =
          Provider.of<BudgetProvider>(context, listen: false);
      await transactionProvider.addTransaction(transaction, budgetProvider);

      // Clear fields
      scanProvider.clearScannedReceipt();
      _amountController.clear();
      _noteController.clear();
      _selectedCategory = null;

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transaction saved successfully!'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving transaction: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Receipt'),
        elevation: 0,
      ),
      body: Consumer<ReceiptScanningProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Illustration/Icon
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.receipt_long,
                            size: 80,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Scan Your Receipt',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Take a photo of your receipt to automatically extract transaction details',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // Camera Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => _scanFromCamera(context),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Take Photo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Gallery Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: () => _scanFromGallery(context),
                    icon: const Icon(Icons.image),
                    label: const Text('Choose from Gallery'),
                  ),
                ),

                const SizedBox(height: 40),

                // Features Section
                Text(
                  'Smart Features',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildFeatureItem(
                  icon: Icons.auto_fix_high,
                  title: 'Amount Detection',
                  description: 'Automatically extracts the total amount',
                ),
                const SizedBox(height: 12),
                _buildFeatureItem(
                  icon: Icons.tag,
                  title: 'Category Detection',
                  description: 'Suggests category based on vendor',
                ),
                const SizedBox(height: 12),
                _buildFeatureItem(
                  icon: Icons.edit,
                  title: 'Easy Editing',
                  description: 'Review and modify extracted details',
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.blue),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
