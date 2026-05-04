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
        Colors.green,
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