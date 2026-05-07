/// # Edit Transaction Screen
/// 
/// Form for editing existing transactions.
/// Currently not actively used but available for enhancement.
/// 
/// **Potential Features:**
/// - Edit amount
/// - Edit category
/// - Edit notes
/// - Change transaction type
/// - Update timestamp
/// 
/// **Note:** This screen can be implemented to allow users to
/// modify transactions after creation, with proper budget recalculation.

import 'package:flutter/material.dart';

class EditTransactionScreen
    extends StatefulWidget {
  const EditTransactionScreen(
      {super.key});

  @override
  State<EditTransactionScreen>
  createState() =>
      _EditTransactionScreenState();
}

class _EditTransactionScreenState
    extends State<
        EditTransactionScreen> {
  final amountController =
  TextEditingController();

  final noteController =
  TextEditingController();

  String type = "Expense";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        const Text("Edit"),
        backgroundColor:
        const Color(0xFF7C3AED),
      ),

      body: Padding(
        padding:
        const EdgeInsets.all(
            20),
        child: Column(
          children: [
            TextField(
              controller:
              amountController,
              decoration:
              const InputDecoration(
                labelText:
                "Amount",
              ),
            ),

            const SizedBox(
                height: 15),

            DropdownButtonFormField(
              initialValue: type,
              items: const [
                DropdownMenuItem(
                  value:
                  "Expense",
                  child: Text(
                      "Expense"),
                ),
                DropdownMenuItem(
                  value:
                  "Income",
                  child: Text(
                      "Income"),
                ),
              ],
              onChanged:
                  (value) {
                setState(() {
                  type =
                  value!;
                });
              },
            ),

            const SizedBox(
                height: 15),

            TextField(
              controller:
              noteController,
              decoration:
              const InputDecoration(
                labelText:
                "Note",
              ),
            ),

            const SizedBox(
                height: 20),

            SizedBox(
              width:
              double.infinity,
              child:
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(
                      context);
                },
                style:
                ElevatedButton.styleFrom(
                  backgroundColor:
                  Colors.green,
                ),
                child:
                const Text(
                  "Update",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}